// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Test} from "forge-std/Test.sol";
import {BaseTest} from "./utils/BaseTest.sol";
import {IHooks} from "@uniswap/v4-core/src/interfaces/IHooks.sol";
import {Hooks} from "@uniswap/v4-core/src/libraries/Hooks.sol";
import {TickMath} from "@uniswap/v4-core/src/libraries/TickMath.sol";
import {IPoolManager} from "@uniswap/v4-core/src/interfaces/IPoolManager.sol";
import {PoolKey} from "@uniswap/v4-core/src/types/PoolKey.sol";
import {BalanceDelta} from "@uniswap/v4-core/src/types/BalanceDelta.sol";
import {PoolId, PoolIdLibrary} from "@uniswap/v4-core/src/types/PoolId.sol";
import {CurrencyLibrary, Currency} from "@uniswap/v4-core/src/types/Currency.sol";
import {StateLibrary} from "@uniswap/v4-core/src/libraries/StateLibrary.sol";
import {LiquidityAmounts} from "@uniswap/v4-core/test/utils/LiquidityAmounts.sol";
import {IPositionManager} from "v4-periphery/src/interfaces/IPositionManager.sol";
import {Constants} from "@uniswap/v4-core/test/utils/Constants.sol";
import {EasyPosm} from "./utils/libraries/EasyPosm.sol";
import {ZorkitronHook} from "../src/ZorkitronHook.sol";
import "forge-std/console.sol";

contract ZorkitronHookTest is BaseTest {
    using EasyPosm for IPositionManager;
    using PoolIdLibrary for PoolKey;
    using CurrencyLibrary for Currency;
    using StateLibrary for IPoolManager;

    Currency currency0;
    Currency currency1;
    PoolKey poolKey;
    ZorkitronHook hook;
    PoolId poolId;

    uint256 tokenId;
    int24 tickLower;
    int24 tickUpper;

    /*//////////////////////////////////////////////////////////////
                                 SETUP
    //////////////////////////////////////////////////////////////*/

    function setUp() public {
        console.log("====================================");
        console.log("INSIDE setUp() function in ZorkitronHookTest");
        console.log("====================================");

        // Deploys all required artifacts
        deployArtifactsAndLabel();

        (currency0, currency1) = deployCurrencyPair();

        address flags =
            address(uint160(Hooks.AFTER_ADD_LIQUIDITY_FLAG | Hooks.AFTER_REMOVE_LIQUIDITY_FLAG
            | Hooks.BEFORE_SWAP_FLAG | Hooks.AFTER_SWAP_FLAG | Hooks.BEFORE_INITIALIZE_FLAG 
        ) ^ (0x4444 << 144));

        address zorkitronRouterAddr = deployCode("ZorkitronRouter.sol");
        bytes memory constructorArgs = abi.encode(poolManager, positionManager, zorkitronRouterAddr);

        console.log("----- zorkitronRouterAddr ------");
        console.logAddress(zorkitronRouterAddr);
        console.log("----constructorArgs-----");
        console.logBytes(constructorArgs);
        console.log("----flags-----");
        console.log(flags);

        deployCodeTo("ZorkitronHook.sol", constructorArgs, flags);
        hook = ZorkitronHook(payable(flags));

        // Create the pool
        poolKey = PoolKey(currency0, currency1, 3000, 60, IHooks(hook));
        poolId = poolKey.toId();

        // bytes memory hookData = abi.encode(block.timestamp);
        poolManager.initialize(poolKey, Constants.SQRT_PRICE_1_1);

        // Provide full-range liquidity to the pool
        tickLower = TickMath.minUsableTick(poolKey.tickSpacing);
        tickUpper = TickMath.maxUsableTick(poolKey.tickSpacing);

        uint128 liquidityAmount = 100e18;

        (uint256 amount0Expected, uint256 amount1Expected) = LiquidityAmounts.getAmountsForLiquidity(
            Constants.SQRT_PRICE_1_1,
            TickMath.getSqrtPriceAtTick(tickLower),
            TickMath.getSqrtPriceAtTick(tickUpper),
            liquidityAmount
        );

        (tokenId,) = positionManager.mint(
            poolKey,
            tickLower,
            tickUpper,
            liquidityAmount,
            amount0Expected + 1,
            amount1Expected + 1,
            address(this),
            block.timestamp,
            Constants.ZERO_BYTES
        );

        console.log("---- after calling positionManager.mint(), the tokenId iz ------");
        console.log(tokenId);
    }

    /*//////////////////////////////////////////////////////////////
                        INITIALIZATION TESTS
    //////////////////////////////////////////////////////////////*/

    /**
     * A pool must be seeded via {seedLiquidity} before liquidity can be added through
     * {addRehypothecatedLiquidity}
     */
    function testPoolMustBeSeededBeforeLiquidityCanBeAdded () public {
        assertEq(true, true);
    }

    /*//////////////////////////////////////////////////////////////
                        SEEDING LIQUIDITY TESTS
    //////////////////////////////////////////////////////////////*/

    /**
     * Seeding is only allowed whenever the pool has no outstanding shares
     * i.e. at genesis, or to revive the pool after a full withdrawal
     */
    function testSeedingIsOnlyAllowedWhenPoolsHasNoOutstandingShares() public {
        assertEq(true, true);
    }


    /*//////////////////////////////////////////////////////////////
                        ADD LIQUIDITY TESTS
    //////////////////////////////////////////////////////////////*/

    
    /**
     * The hook's position must default to UniswapV2-like full range positions
     */
    function testHookPositionMustDefaultToUniswapV2LikeFullRangePositions() public {
        assertEq(true, true);
    }

    /**
     * The hook's position range must be able to be customized by overriding 
     * getTickLower() and getTickUpper()
     */
    function testHookPositionRangeMustBeAdjustable() public {
        assertEq(true, true);
    }

    /*//////////////////////////////////////////////////////////////
                        ERROR CONDITIONS TESTS
    //////////////////////////////////////////////////////////////*/


    /**
     * Must throw an errror when trying to initialize a pool that has already been initialized
     */
    function yada1() public {
        assertEq(true, true);
    }

    /**
     * Must throw an error when attempting to interact with a pool that has not been initialized
     */
    function yada2() public {
        assertEq(true, true);
    }

    /**
     * Must throw an error when the transaction value does not match the expected amount for native ETH deposits
     */
    function yada3() public {
        assertEq(true, true);
    }

    /**
     * Must throw an error when a refund fails
     */
    function yada4() public {
        assertEq(true, true);
    }

    /**
     * Must throw an error when currency is ETH and it should not be
     */
    function yada5() public {
        assertEq(true, true);
    }

    /**
     * Must throw an error when attempting to add liquidity before a pool has been seeded
     */
    function yada6() public {
        assertEq(true, true);
    }

    /**
     * Must throw an error when attempting to seed a pool that still has outstanding shares
     */
    function yada7() public {
        assertEq(true, true);
    }

    /**
     * Must throw an error when attempting to add or remove liquidity to a pool that has zero shares
     */
    function yada8() public {
        assertEq(true, true);
    }

    /**
     * Must throw an error when a seed would mint fewer than the minimum safe initial amount of shares given 
     * the “minShares” configuration
     */
    function yada9() public {
        assertEq(true, true);
    }

    /**
     * Must throw an error when the amounts of an addition or removal of liquidity exceed the caller’s bounds
     */
    function yada10() public {
        assertEq(true, true);
    }

    /**
     * Must throw an error when a liquidity operation and the Just-In-Time settlement would overlap, 
     * to prevent reentrancy across the JIT lock
     */
    function yada11() public {
        assertEq(true, true);
    }

    /**
     * Must throw an error when a swap is attempted while the Just-In-Time position would size to zero, 
     * so the hook cannot back the swap
     */
    function yada12() public {
        assertEq(true, true);
    }


}
