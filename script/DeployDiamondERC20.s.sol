// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "src/interfaces/IDiamond.sol";
import "../src/Diamond.sol";
import "../src/facets/DiamondCutFacet.sol";
import "../src/facets/DiamondLoupeFacet.sol";
import "../src/facets/ERC20Facet.sol";
import "../src/upgradeInitializers/DiamondInit.sol";
import "../src/interfaces/IDiamondCut.sol";

contract DeployDiamondERC20 is Script {
    function run() external {
        // Get private key from environment (expects 0x prefix)
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        // Deploy facets
        DiamondCutFacet diamondCutFacet = new DiamondCutFacet();
        DiamondLoupeFacet diamondLoupeFacet = new DiamondLoupeFacet();
        ERC20Facet erc20Facet = new ERC20Facet();
        DiamondInit diamondInit = new DiamondInit();

        console.log("DiamondCutFacet deployed at:", address(diamondCutFacet));
        console.log(
            "DiamondLoupeFacet deployed at:",
            address(diamondLoupeFacet)
        );
        console.log("ERC20Facet deployed at:", address(erc20Facet));
        console.log("DiamondInit deployed at:", address(diamondInit));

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
            owner: deployer,
            init: address(0),
            initCalldata: ""
        });

        Diamond diamond = new Diamond(diamondCut, args);
        console.log("Diamond deployed at:", address(diamond));

        // Prepare facet cuts for DiamondLoupe and ERC20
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

        // Prepare initialization data
        DiamondInit.Args memory initArgs = DiamondInit.Args({
            name: "Valerie",
            symbol: "VEE",
            decimals: 18,
            initialSupply: 1000000 * 10 ** 18, // 1 million tokens
            initialHolder: deployer
        });

        bytes memory initCalldata = abi.encodeWithSelector(
            DiamondInit.init.selector,
            initArgs
        );

        // Execute diamond cut with initialization
        IDiamondCut(address(diamond)).diamondCut(
            cut,
            address(diamondInit),
            initCalldata
        );

        console.log("Diamond ERC20 setup complete!");
        console.log("Token Name:", initArgs.name);
        console.log("Token Symbol:", initArgs.symbol);
        console.log("Initial Supply:", initArgs.initialSupply);

        vm.stopBroadcast();
    }
}
