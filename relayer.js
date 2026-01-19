const { ethers } = require("ethers");
const { SuiClient } = require("@mysten/sui.js/client");
const { TransactionBlock } = require("@mysten/sui.js/transactions");
const { Ed25519Keypair } = require("@mysten/sui.js/keypairs/ed25519");

// --- CONFIGURATION ---
const ETH_RPC = "http://127.0.0.1:8545";
const SUI_RPC = "http://127.0.0.1:9000";
const ETH_CONTRACT_ADDRESS = "0x5FbDB2315678afecb367f032d93F642f64180aa3";
const SUI_PACKAGE_ID = "YOUR_SUI_PACKAGE_ID";
const SUI_TREASURY_CAP = "YOUR_SUI_TREASURY_CAP_ID";

// ABIs describe how to talk to the contract
const ETH_ABI = [
    "event TokensBurned(address indexed user, uint256 amount, string suiAddress)"
];

// --- INITIALIZATION ---
const provider = new ethers.JsonRpcProvider(ETH_RPC);
const ethContract = new ethers.Contract(ETH_CONTRACT_ADDRESS, ETH_ABI, provider);
const suiClient = new SuiClient({ url: SUI_RPC });

// For local testing, use a pre-funded Sui keypair
const suiKeypair = Ed25519Keypair.generate(); // Replace with your actual local key

async function runRelayer() {
    console.log("🚀 Relayer started! Listening for Burn events on Ethereum...");

    // 1. Listen for the 'TokensBurned' event on Anvil
    ethContract.on("TokensBurned", async (user, amount, suiAddress) => {
        console.log(`🔥 Burn detected: ${ethers.formatEther(amount)} IBT from ${user}`);
        console.log(`➡️ Relaying to Sui address: ${suiAddress}`);

        try {
            // 2. Build a Sui Transaction to MINT tokens
            const tx = new TransactionBlock();
            tx.moveCall({
                target: `${SUI_PACKAGE_ID}::ibt::mint`,
                arguments: [
                    tx.object(SUI_TREASURY_CAP),
                    tx.pure(amount.toString()), // Convert BigInt to string for Move u64
                    tx.pure(suiAddress),
                ],
            });

            // 3. Execute the transaction on Sui
            const result = await suiClient.signAndExecuteTransactionBlock({
                signer: suiKeypair,
                transactionBlock: tx,
            });

            console.log(`✅ Successfully minted on Sui! TX: ${result.digest}`);
        } catch (err) {
            console.error("❌ Bridge failed:", err);
        }
    });
}

runRelayer();