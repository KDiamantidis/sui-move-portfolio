module my_coin::my_coin {
    use sui::coin::{Self, Coin, TreasuryCap};
    // use sui::transfer;

    // --- One-Time Witness (OTW) ---
    public struct MY_COIN has drop {}

    // --- Initialization ---

    #[allow(deprecated_usage)]
    fun init(witness: MY_COIN, ctx: &mut TxContext) {
        let (treasury_cap, metadata) = coin::create_currency(
            witness,
            6, 
            b"MYC",
            b"MyCoin",
            b"A loyalty token for the SuiHub bootcamp portfolio.",
            option::none(),
            ctx,
        );

        transfer::public_freeze_object(metadata);
        transfer::public_transfer(treasury_cap, ctx.sender());
    }

    // --- Public Functions ---

    public fun mint(
        treasury_cap: &mut TreasuryCap<MY_COIN>,
        amount: u64,
        recipient: address,
        ctx: &mut TxContext,
    ) {
        coin::mint_and_transfer(treasury_cap, amount, recipient, ctx);
    }

    public fun burn(
        treasury_cap: &mut TreasuryCap<MY_COIN>,
        coin: Coin<MY_COIN>,
    ) {
        coin::burn(treasury_cap, coin);
    }

    public fun total_supply(treasury_cap: &TreasuryCap<MY_COIN>): u64 {
        coin::total_supply(treasury_cap)
    }

    // --- Test Helpers ---

    #[test_only]
    public fun test_init(ctx: &mut TxContext) {
        init(MY_COIN {}, ctx);
    }

}