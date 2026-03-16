module sui_escrow::escrow {
    use sui::balance::{Self, Balance};
    use sui::coin::{Self, Coin};
    use sui::sui::SUI;
    use sui::event;

    // Error codes
    const ENotArbiter: u64 = 0;

    // --- Structs ---

    public struct Escrow has key {
        id: UID,
        depositor: address,
        beneficiary: address,
        arbiter: address,
        balance: Balance<SUI>,
    }

    // --- Events ---
    public struct Approved has copy, drop {
        balance: u64,
    }

    // --- Public Functions ---

    public fun create(
        beneficiary: address,
        arbiter: address,
        coin: Coin<SUI>,
        ctx: &mut TxContext
    ) {
        let id = object::new(ctx);
        let depositor = ctx.sender();
        
        let escrow = Escrow {
            id,
            depositor,
            beneficiary,
            arbiter,
            balance: coin::into_balance(coin),
        };

        transfer::share_object(escrow);
    }

    public fun approve(escrow: &mut Escrow, ctx: &mut TxContext) {
        assert!(ctx.sender() == escrow.arbiter, ENotArbiter);

        let amount = balance::value(&escrow.balance);
        let payment_balance = balance::withdraw_all(&mut escrow.balance);
        let payment_coin = coin::from_balance(payment_balance, ctx);
        
        event::emit(Approved { balance: amount });

        transfer::public_transfer(payment_coin, escrow.beneficiary);
    }
}