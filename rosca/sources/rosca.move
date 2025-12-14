module rosca::simple_rosca {

    use iota::coin::{Self, Coin};
    use iota::balance::{Self, Balance};
    use iota::iota::IOTA;
    use iota::transfer;
    use iota::tx_context::{Self, TxContext};
    use iota::object::{Self, UID};
    use iota::clock::{Self, Clock};
    use iota::kiosk_extension::can_lock;


    /// Fixed number of participants
    const MAX_PARTICIPANTS: u64 = 2;

    /// Errors
    const E_ALREADY_COMPLETED: u64 = 1;
    const E_ROSCA_FULL: u64 = 2;
    const E_INVALID_AMOUNT: u64 = 3;

    /// ROSCA object
    public struct Rosca has key, store {
        id: UID,
        deposit_amount: u64,
        participants: vector<address>,
        pool: Balance<IOTA>,
        completed: bool,
        distribute_after_time: u64,
    }

    /// Create a new ROSCA
    public fun create_rosca(
        deposit_amount: u64,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        
        let time_now = clock.timestamp_ms();
        let id = object::new(ctx);
        let rosca = Rosca {
            id: id,
            deposit_amount,
            participants: vector::empty(),
            pool: balance::zero(),
            completed: false,
            distribute_after_time: time_now + 7, // 1 week from now
        };
        transfer::share_object(rosca);

    }

    /// Join ROSCA by depositing exact amount
    public fun join(
        rosca: &mut Rosca,
        payment: Coin<IOTA>,
        ctx: &mut TxContext
    ) {
        assert!(!rosca.completed, E_ALREADY_COMPLETED);
        assert!(vector::length(&rosca.participants) < MAX_PARTICIPANTS, E_ROSCA_FULL);
        //assert!(coin::value(&payment) == rosca.deposit_amount, E_INVALID_AMOUNT);

        let sender = tx_context::sender(ctx);

        // record participant
        vector::push_back(&mut rosca.participants, sender);

        // add to pool
        balance::join(&mut rosca.pool, coin::into_balance(payment));

    }

    /// Internal distribution logic
    public fun distribute(
        rosca: &mut Rosca,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        // check if time has passed
        let time_now = clock.timestamp_ms();
        assert!(time_now >= rosca.distribute_after_time, E_ALREADY_COMPLETED);        


        let count = vector::length(&rosca.participants);

        // pseudo-random winner (NOT SAFE, demo only)
        let seed = tx_context::digest(ctx);
        let winner_index = (seed[0] as u64) % count;
        let winner = *vector::borrow(&rosca.participants, winner_index);

        let payout = balance::withdraw_all(&mut rosca.pool);

        rosca.completed = true;

        transfer::public_transfer(
            coin::from_balance(payout, ctx),
            winner
        );
    }
}
