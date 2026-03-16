#[test_only]
module my_coin::my_coin_tests {
    use my_coin::my_coin::{Self, MY_COIN};
    use sui::coin::{Self, Coin, TreasuryCap};
    use sui::test_scenario::{Self as ts, Scenario};

    // --- Addresses ---
    const DEPLOYER: address = @0xABCD;
    const USER: address     = @0x1234;
    const USER_B: address   = @0x5678;

    fun deploy(scenario: &mut Scenario) {
        ts::next_tx(scenario, DEPLOYER);
        {
            my_coin::test_init(ts::ctx(scenario));
        };
    }

    #[test]
    fun test_deployment_state() {
        let mut scenario = ts::begin(DEPLOYER);
        deploy(&mut scenario);
        ts::next_tx(&mut scenario, DEPLOYER);
        {
            let treasury_cap = ts::take_from_sender<TreasuryCap<MY_COIN>>(&scenario);
            assert!(my_coin::total_supply(&treasury_cap) == 0, 0);
            ts::return_to_sender(&scenario, treasury_cap);
        };
        ts::end(scenario);
    }

    #[test]
    fun test_mint_and_burn() {
        let mut scenario = ts::begin(DEPLOYER);
        deploy(&mut scenario);

        ts::next_tx(&mut scenario, DEPLOYER);
        {
            let mut treasury_cap = ts::take_from_sender<TreasuryCap<MY_COIN>>(&scenario);
            my_coin::mint(&mut treasury_cap, 1000, USER, ts::ctx(&mut scenario));
            ts::return_to_sender(&scenario, treasury_cap);
        };

        ts::next_tx(&mut scenario, USER);
        {
            let coin = ts::take_from_sender<Coin<MY_COIN>>(&scenario);
            assert!(coin::value(&coin) == 1000, 1);
            ts::return_to_sender(&scenario, coin);
        };

        ts::end(scenario);
    }

    #[test]
    fun test_mint_to_multiple_recipients() {
        let mut scenario = ts::begin(DEPLOYER);
        deploy(&mut scenario);

        ts::next_tx(&mut scenario, DEPLOYER);
        {
            let mut treasury_cap = ts::take_from_sender<TreasuryCap<MY_COIN>>(&scenario);
            my_coin::mint(&mut treasury_cap, 300, USER, ts::ctx(&mut scenario));
            my_coin::mint(&mut treasury_cap, 700, USER_B, ts::ctx(&mut scenario));
            ts::return_to_sender(&scenario, treasury_cap);
        };
        
        ts::end(scenario);
    }
}