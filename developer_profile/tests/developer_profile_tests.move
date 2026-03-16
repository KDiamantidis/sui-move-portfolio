#[test_only]
module developer_profile::profile_tests {
    use developer_profile::profile::{Self, DeveloperProfile};
    use sui::test_scenario::{Self as ts, Scenario};

    const DEVELOPER: address = @0xCAFE;

    fun setup(): Scenario {
        let mut scenario = ts::begin(DEVELOPER);
        {
            let ctx = ts::ctx(&mut scenario);
            profile::test_init(ctx);
        };
        
        ts::next_tx(&mut scenario, DEVELOPER);
        {
            let ctx = ts::ctx(&mut scenario);
            profile::mint_and_transfer(b"Alice Dev", ctx);
        };
        scenario
    }

    #[test]
    fun test_initial_state() {
        let mut scenario = setup();
        ts::next_tx(&mut scenario, DEVELOPER);
        {
            let profile = ts::take_from_sender<DeveloperProfile>(&scenario);
            assert!(profile::level(&profile) == 1, 0);
            assert!(profile::projects_completed(&profile) == 0, 1);
            ts::return_to_sender(&scenario, profile);
        };
        ts::end(scenario);
    }

    #[test]
    fun test_level_up_after_three_projects() {
        let mut scenario = setup();

        ts::next_tx(&mut scenario, DEVELOPER);
        {
            let mut profile = ts::take_from_sender<DeveloperProfile>(&scenario);
            profile::complete_project(&mut profile);
            ts::return_to_sender(&scenario, profile);
        };

        ts::next_tx(&mut scenario, DEVELOPER);
        {
            let mut profile = ts::take_from_sender<DeveloperProfile>(&scenario);
            profile::complete_project(&mut profile);
            ts::return_to_sender(&scenario, profile);
        };

        ts::next_tx(&mut scenario, DEVELOPER);
        {
            let mut profile = ts::take_from_sender<DeveloperProfile>(&scenario);
            profile::complete_project(&mut profile);
            assert!(profile::level(&profile) == 2, 4);
            ts::return_to_sender(&scenario, profile);
        };
        ts::end(scenario);
    }

    #[test]
    fun test_second_level_up_at_six_projects() {
        let mut scenario = setup();

        let mut i = 0u64;
        while (i < 6) {
            ts::next_tx(&mut scenario, DEVELOPER);
            {
                let mut profile = ts::take_from_sender<DeveloperProfile>(&scenario);
                profile::complete_project(&mut profile);
                ts::return_to_sender(&scenario, profile);
            };
            i = i + 1;
        };

        ts::next_tx(&mut scenario, DEVELOPER);
        {
            let profile = ts::take_from_sender<DeveloperProfile>(&scenario);
            assert!(profile::level(&profile) == 3, 0);
            ts::return_to_sender(&scenario, profile);
        };
        ts::end(scenario);
    }
}