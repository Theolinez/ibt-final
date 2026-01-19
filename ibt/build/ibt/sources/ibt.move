module ibt::ibt {
    use sui::coin::{Self, TreasuryCap};
    use sui::tx_context::{Self, TxContext};
    use sui::transfer;
    use std::option;
    use sui::event;

    /// The type identifier for the IBT coin
    public struct IBT has drop {}

    /// Event emitted when tokens are burned for bridging to Ethereum
    public struct BurnEvent has copy, drop {
        amount: u64,
        user: address,
        eth_address: vector<u8>,
    }

    /// Register the IBT currency. The deployer receives the TreasuryCap.
    fun init(witness: IBT, ctx: &mut TxContext) {
        let (treasury, metadata) = coin::create_currency(
            witness, 
            9, 
            b"IBT", 
            b"Inter-Blockchain Token", 
            b"Bridgeable Token", 
            option::none(), 
            ctx
        );
        transfer::public_freeze_object(metadata);
        transfer::public_transfer(treasury, tx_context::sender(ctx));
    }

    /// Relayer calls this to mint tokens on Sui after a burn on Ethereum
    public entry fun mint(
        treasury: &mut TreasuryCap<IBT>, 
        amount: u64, 
        recipient: address, 
        ctx: &mut TxContext
    ) {
        coin::mint_and_transfer(treasury, amount, recipient, ctx);
    }

    /// Users call this (or the bridge UI) to burn tokens before moving to Ethereum
    public entry fun burn(treasury: &mut TreasuryCap<IBT>, coin: coin::Coin<IBT>) {
        coin::burn(treasury, coin);
    }

    /// Bridge to Ethereum: burn tokens and emit event for relayer
    public entry fun bridge_to_eth(
        treasury: &mut TreasuryCap<IBT>,
        coin: coin::Coin<IBT>,
        eth_address: vector<u8>,
        ctx: &mut TxContext
    ) {
        let amount = coin::value(&coin);
        let user = tx_context::sender(ctx);
        coin::burn(treasury, coin);
        event::emit(BurnEvent { amount, user, eth_address });
    }
}