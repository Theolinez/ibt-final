# IBT Cross-Chain Bridge

A decentralized bridge for transferring Inter-Blockchain Tokens (IBT) between Ethereum and Sui blockchains. This project demonstrates cross-chain interoperability using smart contracts, a relayer service, and a web interface.

## Features

- **Ethereum Integration**: ERC-20 compatible IBT token with burn/mint functionality.
- **Sui Integration**: Sui coin with burn/mint for IBT.
- **Relayer Service**: Listens for burn events on one chain and mints tokens on the other.
- **Web Interface**: Simple UI for connecting wallets and initiating transfers.
- **Local Development**: Runs on local testnets for Ethereum (Anvil) and Sui.

## Architecture

- **Ethereum Contract** (`src/IBT.sol`): Handles token minting, burning, and emits events for bridging to Sui.
- **Sui Contract** (`ibt/sources/ibt.move`): Manages IBT coin, minting, burning, and events for bridging to Ethereum.
- **Relayer** (`relayer.js`): Monitors Ethereum for burn events and mints on Sui (and vice versa in future updates).
- **Web App** (`index.html`): Frontend for wallet connections and bridge transactions.

## Prerequisites

- **Node.js** (v16 or later)
- **Python** (for serving the web app)
- **Foundry** (for Ethereum development)
- **Sui CLI** (for Sui development)
- **Git**
- **PowerShell** (on Windows)

## Installation

1. **Clone the Repository**:
   ```bash
   git clone https://github.com/yourusername/ibt-final.git
   cd ibt-final
   ```

2. **Install Dependencies**:
   ```bash
   npm install
   ```

3. **Install Foundry** (for Ethereum):
   - Follow [Foundry Installation Guide](https://book.getfoundry.sh/getting-started/installation).
   - Verify: `forge --version`

4. **Install Sui CLI** (for Sui):
   - On Windows, use `suiup` or download from [Sui Releases](https://github.com/MystenLabs/sui/releases).
   - Verify: `sui --version`

5. **Install OpenZeppelin Contracts**:
   ```bash
   forge install OpenZeppelin/openzeppelin-contracts
   ```

## Setup

1. **Build Sui Package**:
   ```bash
   sui move build --path ibt -e testnet
   ```

2. **Deploy Contracts**:
   - **Ethereum**: Start Anvil and deploy:
     ```bash
     anvil --host 0.0.0.0 --port 8545 --mnemonic "test test test test test test test test test test test junk" --chain-id 31337
     forge create --remappings @openzeppelin/=lib/openzeppelin-contracts/ src/IBT.sol:IBT --rpc-url http://localhost:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast
     ```
     Note the deployed address (e.g., `0x5FbDB2315678afecb367f032d93F642f64180aa3`).

   - **Sui**: Start Sui network (as Administrator on Windows):
     ```bash
     sui start --force-regenesis --with-faucet
     sui client publish ibt --gas-budget 10000000
     ```
     Note the Package ID and Treasury Cap ID.

3. **Update Relayer**:
   Edit `relayer.js` with the deployed addresses:
   ```javascript
   const ETH_CONTRACT_ADDRESS = "YOUR_ETH_ADDRESS";
   const SUI_PACKAGE_ID = "YOUR_SUI_PACKAGE_ID";
   const SUI_TREASURY_CAP = "YOUR_SUI_TREASURY_CAP_ID";
   ```

## Running

1. **Start Networks**:
   - Ethereum: `anvil --host 0.0.0.0 --port 8545 --mnemonic "test test test test test test test test test test test junk" --chain-id 31337`
   - Sui: `sui start --force-regenesis --with-faucet` (as Admin)

2. **Run Relayer**:
   ```bash
   node relayer.js
   ```

3. **Serve Web App**:
   ```bash
   python -m http.server 8080
   ```
   Open http://localhost:8080.

## Usage

- Connect MetaMask to `http://localhost:8545`.
- For Sui, enter a local address (e.g., from `sui client active-address`).
- Select source/destination chains, enter amount, and bridge.
- Currently supports Ethereum to Sui; Sui to Ethereum requires additional web app updates.

## Testing

- Use Anvil's pre-funded accounts for Ethereum.
- Use Sui faucet: `sui client faucet`.
- Test small transfers to verify relayer functionality.

## Contributing

1. Fork the repository.
2. Create a feature branch: `git checkout -b feature-name`.
3. Commit changes: `git commit -am 'Add feature'`.
4. Push: `git push origin feature-name`.
5. Submit a pull request.

## License

MIT License. See LICENSE for details.

## Disclaimer

This is a proof-of-concept for educational purposes. Not intended for production use. Test thoroughly and use at your own risk.