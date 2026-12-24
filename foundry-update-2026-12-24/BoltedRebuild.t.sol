// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.24;
import "../src/BoltedAudioValueRegistry.sol";
import "../src/BoltedCommissionCampaigns.sol";
// Adversarial tests, no forge-std. NOT executed in authoring env (no forge/solc).
interface Vm { function prank(address) external; function expectRevert() external; }
contract MockUSDC {
    mapping(address=>uint256) public balanceOf; mapping(address=>mapping(address=>uint256)) public allowance;
    function mint(address t,uint256 a) external { balanceOf[t]+=a; }
    function approve(address s,uint256 a) external returns(bool){ allowance[msg.sender][s]=a; return true; }
    function transferFrom(address f,address t,uint256 a) external returns(bool){
        require(balanceOf[f]>=a && allowance[f][msg.sender]>=a,"mock");
        allowance[f][msg.sender]-=a; balanceOf[f]-=a; balanceOf[t]+=a; return true; }
}
contract BoltedRebuildTest {
    Vm vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);
    MockUSDC usdc; BoltedAudioValueRegistry reg; BoltedCommissionCampaigns camp;
    address artist=address(0xA1); address fan=address(0xF1); address treasury=address(0x7);
    uint256 track;
    function setUp() public {
        usdc=new MockUSDC();
        reg=new BoltedAudioValueRegistry(address(usdc),treasury,
            BoltedAudioValueRegistry.FeeSchedule(10_000,10_000,10_000,10_000,10_000));
        camp=new BoltedCommissionCampaigns(address(reg));
        reg.setCommissionRouter(address(camp));
        usdc.mint(artist,100_000_000); usdc.mint(fan,100_000_000);
        vm.prank(artist); usdc.approve(address(reg),type(uint256).max);
        vm.prank(fan); usdc.approve(address(reg),type(uint256).max);
        vm.prank(artist); track=reg.createTrack(250_000,bytes32(uint256(1)),"m","s","c");
    }
    function hashes(uint256 n) internal pure returns(bytes32[] memory h){
        h=new bytes32[](n); for(uint256 i=0;i<n;i++) h[i]=bytes32(i+1); }
    function testArtistBulkMintNoSelfPrice() public {
        (uint256 a,uint256 t,uint256 total)=reg.quoteMint(artist,track,100);
        require(a==0 && t==1_000_000 && total==1_000_000,"artist quote"); // $1 fees only
        uint256 before=usdc.balanceOf(artist);
        vm.prank(artist); reg.bulkMint(track,100,1,1_000_000,hashes(100));
        require(before-usdc.balanceOf(artist)==1_000_000,"artist paid fees only");
    }
    function testFanBulkMintPricePlusFees() public {
        (uint256 a,uint256 t,uint256 total)=reg.quoteMint(fan,track,100);
        require(a==25_000_000 && t==1_000_000 && total==26_000_000,"fan quote");
        vm.prank(fan); reg.bulkMint(track,100,1,26_000_000,hashes(100));
        require(usdc.balanceOf(artist)==100_000_000+25_000_000,"artist proceeds");
    }
    function testZeroPrice() public {
        vm.prank(artist); uint256 free=reg.createTrack(0,bytes32(uint256(2)),"m","s","c");
        (,,uint256 total)=reg.quoteMint(fan,free,10); require(total==100_000,"zero price fees only");
    }
    function testDirectHookBypassFails() public {
        vm.expectRevert();
        reg.settleSlotBuy(fan,artist,track,1,250_000,address(0),0,1_000_000);
    }
    function testPlainTransferBlocked() public {
        vm.prank(artist); reg.bulkMint(track,10,1,100_000,hashes(10));
        vm.prank(artist); vm.expectRevert(); reg.transferFrom(artist,fan,1);
    }
    function testTransferZeroesAnchor() public {
        vm.prank(artist); reg.bulkMint(track,10,1,100_000,hashes(10));
        vm.prank(artist); reg.sendCopy(1,fan);
        require(reg.tokenWotsPkHash(1)==bytes32(0) && !reg.canPlay(1,fan),"anchor zeroed");
        vm.prank(fan); reg.registerProfile();
        vm.prank(fan); reg.anchorTokenWots(1,bytes32(uint256(99)));
        require(reg.canPlay(1,fan),"re-anchored standing unlock");
    }
    function testMaxTotalAndBatchBounds() public {
        vm.prank(fan); vm.expectRevert(); reg.bulkMint(track,9,1,type(uint256).max,hashes(9));
        vm.prank(fan); vm.expectRevert(); reg.bulkMint(track,101,1,type(uint256).max,hashes(101));
        vm.prank(fan); vm.expectRevert(); reg.bulkMint(track,10,1,1,hashes(10));
    }
    function testSampleOnceArtistFree() public {
        vm.prank(artist); reg.hearSample(track);
        vm.prank(fan); reg.hearSample(track);
        uint256 b=usdc.balanceOf(fan); vm.prank(fan); reg.hearSample(track);
        require(usdc.balanceOf(fan)==b,"second sample free");
    }
}
