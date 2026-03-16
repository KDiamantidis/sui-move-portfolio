module developer_profile::profile {
    use std::string::{Self, String};
    use sui::event;
    use sui::package;
    use sui::display;

    /// One-Time Witness (OTW) to claim Publisher rights.
    /// Named after the module but in ALL CAPS.
    public struct PROFILE has drop {}

    // --- Structs ---

    public struct DeveloperProfile has key, store {
        id: UID,
        name: String,
        level: u64,
        projects_completed: u64,
    }

    // --- Events ---

    public struct ProfileMinted has copy, drop {
        profile_id: ID,
        owner: address,
    }

    // --- Init Function ---

    fun init(otw: PROFILE, ctx: &mut TxContext) {
        let publisher = package::claim(otw, ctx);
        let keys = vector[
            string::utf8(b"name"),
            string::utf8(b"link"),
            string::utf8(b"image_url"),
            string::utf8(b"description"),
            string::utf8(b"project_url"),
            string::utf8(b"creator"),
        ];

        let values = vector[
            string::utf8(b"{name}"),
            string::utf8(b"https://suihub.io/profile/{id}"),
            string::utf8(b"https://api.dicebear.com/7.x/bottts/svg?seed={name}"),
            string::utf8(b"A dynamic on-chain developer profile for the Sui ecosystem."),
            string::utf8(b"https://github.com/your-username"),
            string::utf8(b"SuiHub Student"),
        ];

        let mut display = display::new_with_fields<DeveloperProfile>(
            &publisher, keys, values, ctx
        );

        display::update_version(&mut display);
        transfer::public_transfer(publisher, ctx.sender());
        transfer::public_transfer(display, ctx.sender());
    }

    // --- Public Functions ---

    public fun mint_profile(
        name: vector<u8>,
        ctx: &mut TxContext,
    ): DeveloperProfile {
        let id = object::new(ctx);
        let profile_id = id.to_inner();
        
        let profile = DeveloperProfile {
            id,
            name: string::utf8(name),
            level: 1,
            projects_completed: 0,
        };

        event::emit(ProfileMinted {
            profile_id,
            owner: ctx.sender(),
        });

        profile 
    }

    #[allow(lint(self_transfer))]
    public(package) entry fun mint_and_transfer(name: vector<u8>, ctx: &mut TxContext) {
        let profile = mint_profile(name, ctx);
        transfer::public_transfer(profile, ctx.sender());
    }

    public fun complete_project(profile: &mut DeveloperProfile) {
        profile.projects_completed = profile.projects_completed + 1;

        if (profile.projects_completed % 3 == 0) {
            profile.level = profile.level + 1;
        };
    }

    // --- Getters ---

    public fun level(profile: &DeveloperProfile): u64 { profile.level }
    public fun projects_completed(profile: &DeveloperProfile): u64 { profile.projects_completed }
    public fun name(profile: &DeveloperProfile): &String { &profile.name }

    // --- Test Helpers ---

    #[test_only]
    public fun test_init(ctx: &mut TxContext) {
        init(PROFILE {}, ctx);
    }
}