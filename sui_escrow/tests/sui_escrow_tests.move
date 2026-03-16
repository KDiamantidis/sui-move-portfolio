#[test_only]
module sui_escrow::escrow_tests {
    use sui::test_scenario as ts;
    use sui::coin::{Self, Coin};
    use sui::sui::SUI;
    use sui_escrow::escrow::{Self, Escrow};

    #[test]
    fun test_escrow_flow() {
        let owner = @0xABC;
        let beneficiary = @0x123;
        let arbiter = @0x456;
        let mut scenario_val = ts::begin(owner);
        let scenario = &mut scenario_val;

        ts::next_tx(scenario, owner);
        {
            let payment = coin::mint_for_testing<SUI>(100, ts::ctx(scenario));
            escrow::create(beneficiary, arbiter, payment, ts::ctx(scenario));
        };

        ts::next_tx(scenario, arbiter);
        {
            let mut escrow_obj = ts::take_shared<Escrow>(scenario);
            escrow::approve(&mut escrow_obj, ts::ctx(scenario));
            ts::return_shared(escrow_obj);
        };

        ts::next_tx(scenario, beneficiary);
        {
            let coin = ts::take_from_address<Coin<SUI>>(scenario, beneficiary);
            assert!(coin::value(&coin) == 100, 0);
            ts::return_to_address(beneficiary, coin);
        };
        
        ts::end(scenario_val);
    }

    #[test]
    #[expected_failure(abort_code = sui_escrow::escrow::ENotArbiter)]
    fun test_unauthorized_approve() {
        let owner = @0xABC;
        let beneficiary = @0x123;
        let arbiter = @0x456;
        let hacker = @0x666;
        let mut scenario_val = ts::begin(owner);
        let scenario = &mut scenario_val;

        ts::next_tx(scenario, owner);
        {
            let payment = coin::mint_for_testing<SUI>(100, ts::ctx(scenario));
            escrow::create(beneficiary, arbiter, payment, ts::ctx(scenario));
        };

        ts::next_tx(scenario, hacker);
        {
            let mut escrow_obj = ts::take_shared<Escrow>(scenario);
            escrow::approve(&mut escrow_obj, ts::ctx(scenario));
            ts::return_shared(escrow_obj);
        };

        ts::end(scenario_val);
    }
}