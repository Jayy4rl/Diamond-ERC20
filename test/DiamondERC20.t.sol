// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/Diamond.sol";
import "../src/interfaces/IDiamond.sol";
import "../src/facets/DiamondCutFacet.sol";
import "../src/facets/DiamondLoupeFacet.sol";
import "../src/facets/ERC20Facet.sol";
import "../src/upgradeInitializers/DiamondInit.sol";
import "../src/interfaces/IDiamondCut.sol";
import "../src/interfaces/IDiamondLoupe.sol";
import "../src/interfaces/IERC20.sol";

contract DiamondERC20Test is Test {
    Diamond diamond;
    DiamondCutFacet diamondCutFacet;
    DiamondLoupeFacet diamondLoupeFacet;
    ERC20Facet erc20Facet;
    DiamondInit diamondInit;

    address owner;
    address user1;
    address user2;

    uint256 constant INITIAL_SUPPLY = 1000000 * 10 ** 18;

    function setUp() public {
        owner = address(this);
        user1 = address(0x1);
        user2 = address(0x2);

        // Deploy facets
        diamondCutFacet = new DiamondCutFacet();
        diamondLoupeFacet = new DiamondLoupeFacet();
        erc20Facet = new ERC20Facet();
        diamondInit = new DiamondInit();

        // Deploy Diamond
        IDiamond.FacetCut[] memory diamondCut = new IDiamond.FacetCut[](1);
        bytes4[] memory diamondCutSelectors = new bytes4[](1);
        diamondCutSelectors[0] = IDiamondCut.diamondCut.selector;

        diamondCut[0] = IDiamond.FacetCut({
            facetAddress: address(diamondCutFacet),
            action: IDiamond.FacetCutAction.Add,
            functionSelectors: diamondCutSelectors
        });

        DiamondArgs memory args = DiamondArgs({
            owner: owner,
            init: address(0),
            initCalldata: ""
        });

        diamond = new Diamond(diamondCut, args);
        // Prepare facet cuts
        IDiamond.FacetCut[] memory cut = new IDiamond.FacetCut[](2);

        // DiamondLoupe facet
        bytes4[] memory loupeSelectors = new bytes4[](4);
        loupeSelectors[0] = DiamondLoupeFacet.facets.selector;
        loupeSelectors[1] = DiamondLoupeFacet.facetFunctionSelectors.selector;
        loupeSelectors[2] = DiamondLoupeFacet.facetAddresses.selector;
        loupeSelectors[3] = DiamondLoupeFacet.facetAddress.selector;

        cut[0] = IDiamond.FacetCut({
            facetAddress: address(diamondLoupeFacet),
            action: IDiamond.FacetCutAction.Add,
            functionSelectors: loupeSelectors
        });

        // ERC20 facet
        bytes4[] memory erc20Selectors = new bytes4[](10);
        erc20Selectors[0] = ERC20Facet.name.selector;
        erc20Selectors[1] = ERC20Facet.symbol.selector;
        erc20Selectors[2] = ERC20Facet.decimals.selector;
        erc20Selectors[3] = ERC20Facet.totalSupply.selector;
        erc20Selectors[4] = ERC20Facet.balanceOf.selector;
        erc20Selectors[5] = ERC20Facet.transfer.selector;
        erc20Selectors[6] = ERC20Facet.allowance.selector;
        erc20Selectors[7] = ERC20Facet.approve.selector;
        erc20Selectors[8] = ERC20Facet.transferFrom.selector;
        erc20Selectors[9] = ERC20Facet.mint.selector;

        cut[1] = IDiamond.FacetCut({
            facetAddress: address(erc20Facet),
            action: IDiamond.FacetCutAction.Add,
            functionSelectors: erc20Selectors
        });

        // Initialize ERC20
        DiamondInit.Args memory initArgs = DiamondInit.Args({
            name: "Valerie",
            symbol: "VEE",
            decimals: 18,
            initialSupply: INITIAL_SUPPLY,
            initialHolder: owner
        });

        bytes memory initCalldata = abi.encodeWithSelector(
            DiamondInit.init.selector,
            initArgs
        );

        // Execute diamond cut
        IDiamondCut(address(diamond)).diamondCut(
            cut,
            address(diamondInit),
            initCalldata
        );
    }

    function testDiamondLoupe() public {
        IDiamondLoupe loupe = IDiamondLoupe(address(diamond));

        // Test facetAddresses
        address[] memory facetAddresses = loupe.facetAddresses();
        assertEq(facetAddresses.length, 3); // DiamondCut, DiamondLoupe, ERC20

        // Test facets
        IDiamondLoupe.Facet[] memory facets = loupe.facets();
        assertEq(facets.length, 3);

        // Test facetAddress
        address erc20FacetAddr = loupe.facetAddress(IERC20.transfer.selector);
        assertEq(erc20FacetAddr, address(erc20Facet));
    }

    function testERC20Metadata() public {
        IERC20 token = IERC20(address(diamond));

        assertEq(token.name(), "Valerie");
        assertEq(token.symbol(), "VEE");
        assertEq(token.decimals(), 18);
        assertEq(token.totalSupply(), INITIAL_SUPPLY);
    }

    function testInitialBalance() public {
        IERC20 token = IERC20(address(diamond));
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY);
        assertEq(token.balanceOf(user1), 0);
    }

    function testTransfer() public {
        IERC20 token = IERC20(address(diamond));
        uint256 amount = 1000 * 10 ** 18;

        bool success = token.transfer(user1, amount);
        assertTrue(success);

        assertEq(token.balanceOf(owner), INITIAL_SUPPLY - amount);
        assertEq(token.balanceOf(user1), amount);
    }

    function testApproveAndTransferFrom() public {
        IERC20 token = IERC20(address(diamond));
        uint256 amount = 500 * 10 ** 18;

        // Approve user1 to spend tokens
        bool approveSuccess = token.approve(user1, amount);
        assertTrue(approveSuccess);
        assertEq(token.allowance(owner, user1), amount);

        // Transfer from owner to user2 as user1
        vm.prank(user1);
        bool transferSuccess = token.transferFrom(owner, user2, amount);
        assertTrue(transferSuccess);

        assertEq(token.balanceOf(owner), INITIAL_SUPPLY - amount);
        assertEq(token.balanceOf(user2), amount);
        assertEq(token.allowance(owner, user1), 0);
    }

    function testTransferFromInsufficientAllowance() public {
        IERC20 token = IERC20(address(diamond));
        uint256 approvedAmount = 100 * 10 ** 18;
        uint256 transferAmount = 200 * 10 ** 18;

        token.approve(user1, approvedAmount);

        vm.prank(user1);
        vm.expectRevert("ERC20: insufficient allowance");
        token.transferFrom(owner, user2, transferAmount);
    }

    function testTransferInsufficientBalance() public {
        IERC20 token = IERC20(address(diamond));

        vm.prank(user1);
        vm.expectRevert("ERC20: transfer amount exceeds balance");
        token.transfer(user2, 100 * 10 ** 18);
    }

    function testTransferToZeroAddress() public {
        IERC20 token = IERC20(address(diamond));

        vm.expectRevert("ERC20: transfer to the zero address");
        token.transfer(address(0), 100 * 10 ** 18);
    }

    function testApproveToZeroAddress() public {
        IERC20 token = IERC20(address(diamond));

        vm.expectRevert("ERC20: approve to the zero address");
        token.approve(address(0), 100 * 10 ** 18);
    }

    function testMint() public {
        IERC20 token = IERC20(address(diamond));
        uint256 mintAmount = 500 * 10 ** 18;
        uint256 initialTotalSupply = token.totalSupply();

        // User1 mints tokens
        vm.prank(user1);
        (bool success, bytes memory data) = address(diamond).call(
            abi.encodeWithSignature("mint(address,uint256)", user1, mintAmount)
        );
        assertTrue(success);

        assertEq(token.balanceOf(user1), mintAmount);
        assertEq(token.totalSupply(), initialTotalSupply + mintAmount);
    }

    function testMintMultipleUsers() public {
        IERC20 token = IERC20(address(diamond));
        uint256 mintAmount1 = 100 * 10 ** 18;
        uint256 mintAmount2 = 200 * 10 ** 18;
        uint256 initialTotalSupply = token.totalSupply();

        // User1 mints
        vm.prank(user1);
        (bool success1, ) = address(diamond).call(
            abi.encodeWithSignature("mint(address,uint256)", user1, mintAmount1)
        );
        assertTrue(success1);

        // User2 mints
        vm.prank(user2);
        (bool success2, ) = address(diamond).call(
            abi.encodeWithSignature("mint(address,uint256)", user2, mintAmount2)
        );
        assertTrue(success2);

        assertEq(token.balanceOf(user1), mintAmount1);
        assertEq(token.balanceOf(user2), mintAmount2);
        assertEq(
            token.totalSupply(),
            initialTotalSupply + mintAmount1 + mintAmount2
        );
    }

    function testMintToZeroAddress() public {
        vm.expectRevert("ERC20: mint to the zero address");
        address(diamond).call(
            abi.encodeWithSignature(
                "mint(address,uint256)",
                address(0),
                100 * 10 ** 18
            )
        );
    }
}
