// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.24;

import {WOTSVerifier} from "../src/WOTSVerifier.sol";
import {DBPreceptPQWallet, PackedUserOperation} from "../src/DBPreceptPQWallet.sol";
import {DBPreceptPermitRegistry} from "../src/DBPreceptPermitRegistry.sol";
import {StorkWalletFactory} from "../src/StorkWalletFactory.sol";

interface Vm {
    function warp(uint256) external;
    function prank(address) external;
    function deal(address, uint256) external;
    function chainId(uint256) external;
    function expectRevert() external;
}

contract MockERC20 {
    mapping(address => uint256) public balanceOf;
    function mint(address to, uint256 amount) external { balanceOf[to] += amount; }
    function transfer(address to, uint256 amount) external returns (bool) {
        require(balanceOf[msg.sender] >= amount, "bal");
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        return true;
    }
}

/// @notice Adversarial tests for the fixed generation. No forge-std dependency.
///         The test contract acts as EntryPoint and permit issuer.
contract StorkFixedTest {
    Vm constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);
    address constant GUARDIAN = address(0x6A11);
    address constant ATTACKER = address(0xBAD);
    address constant RECIPIENT = address(0xCAFE);
    address constant SPENDER = address(0x5EED);

    WOTSVerifier verifier;
    MockERC20 token;

    receive() external payable {}

    function setUp() public {
        vm.chainId(137);
        verifier = new WOTSVerifier();
        token = new MockERC20();
    }

    // ---- WOTS helpers (test-only key generation) ----
    function _sk(bytes32 seed, uint256 i) internal pure returns (bytes32) {
        return keccak256(abi.encode(seed, i));
    }

    function _hashN(bytes32 x, uint256 n) internal pure returns (bytes32) {
        for (uint256 i = 0; i < n; i++) x = keccak256(abi.encodePacked(x));
        return x;
    }

    function _pkHash(bytes32 seed) internal view returns (bytes32) {
        bytes32[67] memory endpoints;
        for (uint256 i = 0; i < 67; i++) endpoints[i] = _hashN(_sk(seed, i), 15);
        return verifier.pkHashOf(endpoints);
    }

    function _sign(bytes32 seed, bytes32 digest) internal view returns (bytes memory sig) {
        uint8[67] memory n = verifier.nibblesOf(digest);
        for (uint256 i = 0; i < 67; i++) {
            sig = abi.encodePacked(sig, _hashN(_sk(seed, i), n[i]));
        }
    }

    function _deploy(bytes32 seed)
        internal
        returns (DBPreceptPQWallet wallet, DBPreceptPermitRegistry registry)
    {
        registry = new DBPreceptPermitRegistry(address(this));
        wallet = new DBPreceptPQWallet(
            address(this), address(verifier), address(registry), GUARDIAN, _pkHash(seed)
        );
        registry.bindWallet(address(wallet));
    }

    function _op(
        DBPreceptPQWallet wallet,
        bytes32 seed,
        bytes32 nextPkHash,
        uint256 nonce
    ) internal view returns (PackedUserOperation memory op, bytes32 userOpHash) {
        op.sender = address(wallet);
        op.nonce = nonce;
        op.callData = hex"1234";
        userOpHash = keccak256(abi.encode(address(wallet), nonce, op.callData));
        bytes32 digest = wallet.validationDigest(op, userOpHash, nextPkHash);
        op.signature = abi.encode(_sign(seed, digest), nextPkHash);
    }

    function _assert(bool cond, string memory msg_) internal pure {
        require(cond, msg_);
    }

    // ---- 1. Substituted nextPkHash fails; valid rotation succeeds ----
    function testSubstitutedNextPkHashFails() public {
        bytes32 seed0 = keccak256("k0");
        bytes32 nextPk = _pkHash(keccak256("k1"));
        bytes32 attackerPk = _pkHash(keccak256("attacker"));
        (DBPreceptPQWallet wallet,) = _deploy(seed0);
        (PackedUserOperation memory op, bytes32 h) = _op(wallet, seed0, nextPk, 0);
        // Attacker substitutes nextPkHash in the signature field.
        (bytes memory sig,) = abi.decode(op.signature, (bytes, bytes32));
        op.signature = abi.encode(sig, attackerPk);
        uint256 result = wallet.validateUserOp(op, h, 0);
        _assert(result == 1, "substituted nextPkHash must fail");
        _assert(wallet.wotsIndex() == 0, "index must not move");
        _assert(wallet.currentWotsPkHash() == _pkHash(seed0), "pk must not rotate to attacker");
    }

    function testValidRotationAndReplayFails() public {
        bytes32 seed0 = keccak256("k0");
        bytes32 nextPk = _pkHash(keccak256("k1"));
        (DBPreceptPQWallet wallet,) = _deploy(seed0);
        (PackedUserOperation memory op, bytes32 h) = _op(wallet, seed0, nextPk, 0);
        _assert(wallet.validateUserOp(op, h, 0) == 0, "valid op must pass");
        _assert(wallet.wotsIndex() == 1, "index rotates");
        _assert(wallet.currentWotsPkHash() == nextPk, "pk rotates to signed next");
        _assert(wallet.validateUserOp(op, h, 0) == 1, "replay must fail");
    }

    function testCrossWalletReplayFails() public {
        bytes32 seed0 = keccak256("k0");
        bytes32 nextPk = _pkHash(keccak256("k1"));
        (DBPreceptPQWallet walletA,) = _deploy(seed0);
        (DBPreceptPQWallet walletB,) = _deploy(seed0); // same key, different wallet
        (PackedUserOperation memory op, bytes32 h) = _op(walletA, seed0, nextPk, 0);
        op.sender = address(walletB); // digest binds wallet address: must fail
        _assert(walletB.validateUserOp(op, h, 0) == 1, "cross-wallet replay must fail");
    }

    // ---- 2. Recovery: copied calldata, delay, cancel, one-time ----
    function testRecoveryCopiedCalldataAndDelay() public {
        bytes32 seed0 = keccak256("k0");
        bytes32 replacement = _pkHash(keccak256("recovered"));
        (DBPreceptPQWallet wallet,) = _deploy(seed0);

        // Attacker copying the guardian's calldata shape cannot propose.
        vm.expectRevert();
        vm.prank(ATTACKER);
        wallet.proposeRecovery(replacement, block.timestamp + 10 days);

        vm.prank(GUARDIAN);
        wallet.proposeRecovery(replacement, block.timestamp + 10 days);

        // Too early.
        vm.expectRevert();
        wallet.executeRecovery();

        // Matured: anyone executes, bound replacement only, exactly once.
        vm.warp(block.timestamp + 7 days);
        vm.prank(ATTACKER);
        wallet.executeRecovery();
        _assert(wallet.currentWotsPkHash() == replacement, "re-anchored to bound pk");
        vm.expectRevert();
        wallet.executeRecovery(); // replay fails
    }

    function testRecoveryCancelledByLiveKeyValidation() public {
        bytes32 seed0 = keccak256("k0");
        bytes32 nextPk = _pkHash(keccak256("k1"));
        (DBPreceptPQWallet wallet,) = _deploy(seed0);
        bytes32 evilPk = _pkHash(keccak256("evil"));
        vm.prank(GUARDIAN);
        wallet.proposeRecovery(evilPk, block.timestamp + 10 days);
        (PackedUserOperation memory op, bytes32 h) = _op(wallet, seed0, nextPk, 0);
        _assert(wallet.validateUserOp(op, h, 0) == 0, "live key validates");
        vm.warp(block.timestamp + 8 days);
        vm.expectRevert();
        wallet.executeRecovery(); // auto-cancelled
    }

    function testRecoveryExpiryEnforced() public {
        (DBPreceptPQWallet wallet,) = _deploy(keccak256("k0"));
        bytes32 rPk = _pkHash(keccak256("r"));
        vm.prank(GUARDIAN);
        wallet.proposeRecovery(rPk, block.timestamp + 8 days);
        vm.warp(block.timestamp + 9 days);
        vm.expectRevert();
        wallet.executeRecovery();
    }

    // ---- 4. Permit bounds and invariants ----
    function testPermitCeilingsEnforced() public {
        (, DBPreceptPermitRegistry registry) = _deploy(keccak256("k0"));
        uint256 overCap = registry.MAX_PERMIT_CAP() + 1;
        vm.expectRevert(); // cap above hard ceiling
        registry.issue(SPENDER, address(token), RECIPIENT, overCap, block.timestamp + 1 days);
        vm.expectRevert(); // expiry beyond hard TTL
        registry.issue(SPENDER, address(token), RECIPIENT, 100, block.timestamp + 91 days);
        vm.expectRevert(); // zero recipient (unbound) rejected
        registry.issue(SPENDER, address(token), address(0), 100, block.timestamp + 1 days);
    }

    function testPermitCapRecipientAssetBindingAndRevokeOrdering() public {
        (DBPreceptPQWallet wallet, DBPreceptPermitRegistry registry) = _deploy(keccak256("k0"));
        token.mint(address(wallet), 1000);
        uint256 nonce = registry.issue(SPENDER, address(token), RECIPIENT, 100, block.timestamp + 1 days);

        wallet.executePermittedSpend(nonce, SPENDER, RECIPIENT, address(token), 60);
        _assert(token.balanceOf(RECIPIENT) == 60, "drawdown works");

        vm.expectRevert(); // recipient substitution
        wallet.executePermittedSpend(nonce, SPENDER, ATTACKER, address(token), 1);
        vm.expectRevert(); // cap exceeded (60 + 41 > 100)
        wallet.executePermittedSpend(nonce, SPENDER, RECIPIENT, address(token), 41);

        // Same-block ordering: use mined before revoke succeeded above;
        // after revoke, use reverts in the same block too.
        registry.revoke(nonce);
        vm.expectRevert();
        wallet.executePermittedSpend(nonce, SPENDER, RECIPIENT, address(token), 1);
    }

    function testPermitExpiryBoundary() public {
        (DBPreceptPQWallet wallet, DBPreceptPermitRegistry registry) = _deploy(keccak256("k0"));
        token.mint(address(wallet), 1000);
        uint256 expiry = block.timestamp + 1 days;
        uint256 nonce = registry.issue(SPENDER, address(token), RECIPIENT, 100, expiry);
        vm.warp(expiry); // valid AT expiry second
        wallet.executePermittedSpend(nonce, SPENDER, RECIPIENT, address(token), 10);
        vm.warp(expiry + 1);
        vm.expectRevert();
        wallet.executePermittedSpend(nonce, SPENDER, RECIPIENT, address(token), 10);
    }

    // ---- 5. Factory bounds ----
    function testFactoryTimelockCapAndRenounce() public {
        StorkWalletFactory factory = new StorkWalletFactory(address(this), address(verifier), RECIPIENT);
        uint256 overFee = factory.MAX_CREATION_FEE() + 1;
        vm.expectRevert(); // above hard fee cap
        factory.proposeCreationFee(overFee);
        factory.proposeCreationFee(1 ether);
        vm.expectRevert(); // timelock not matured
        factory.executeProposal();
        vm.warp(block.timestamp + 2 days);
        factory.executeProposal();
        _assert(factory.creationFee() == 1 ether, "fee applies after timelock");
        factory.renounceOwnership();
        vm.expectRevert(); // no owner anymore
        factory.proposeCreationFee(0);
    }

    function testFactoryPairCreationAndPkReuseBlocked() public {
        StorkWalletFactory factory = new StorkWalletFactory(address(this), address(verifier), RECIPIENT);
        bytes32 pk = _pkHash(keccak256("k0"));
        (address wallet, address registry) = factory.createWallet(SPENDER, GUARDIAN, pk);
        _assert(factory.registryOfWallet(wallet) == registry, "pair mapped");
        _assert(factory.pairCount() == 1, "pair count");
        vm.expectRevert(); // initial pkHash reuse across pairs blocked
        factory.createWallet(SPENDER, GUARDIAN, pk);
    }

    // ---- Prefund failure does not burn the key ----
    function testPrefundFailureDoesNotBurnKey() public {
        bytes32 seed0 = keccak256("k0");
        bytes32 nextPk = _pkHash(keccak256("k1"));
        (DBPreceptPQWallet wallet,) = _deploy(seed0);
        (PackedUserOperation memory op, bytes32 h) = _op(wallet, seed0, nextPk, 0);
        // Wallet empty, prefund required: validation fails, key NOT consumed.
        _assert(wallet.validateUserOp(op, h, 1 ether) == 1, "insolvent prefund fails");
        _assert(wallet.wotsIndex() == 0, "key not burned");
        vm.deal(address(wallet), 2 ether);
        _assert(wallet.validateUserOp(op, h, 1 ether) == 0, "same signature works once funded");
        _assert(wallet.wotsIndex() == 1, "rotates once funded");
    }
}
