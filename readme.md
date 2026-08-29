# Escrow Smart Contract
This project implements a trustless ETH escrow smart contract in Solidity.
It allows a buyer to deposit ETH into a contract, which is then securely held until the buyer either confirms delivery or cancels the transaction.
The contract removes the need for trust between parties by enforcing the rules directly on-chain.

# How it works
1. Buyer deposits ETH into the contract.
2. Funds are locked and cannot be accessed by either party.
3. Buyer can then:
    - Confirm delivery -> funds are released to the seller.
    - Cancel the transaction -> funds are refunded to the buyer.

# Roles
- Buyer: deposits and controls the outcome of the transaction.
- Seller: receives the funds once delivery is confirmed.
- Contract: acts as a trustless intermediary holding the funds.

# Smart Contract Features
- Access control via modifiers
- Protection against invalid execution flows
- Immutable buyer/seller addresses
- Custom errors (gas-efficient, OpenZeppelin v5.x style)
- Safe ETH transfers via `call` instead of `transfer`
- Events for on-chain indexing and tracking
- Zero-address validation at deployment

# Functions
## deposit()
Allows the buyer to deposit ETH into the contract.
- Must be called by the buyer
- Requires a non-zero ETH value
- Can only be executed once
- Emits `Deposited`

## confirmDelivery()
Releases the funds to the seller.
- Only callable by the buyer
- Requires that funds have been deposited
- Marks the escrow as completed
- Emits `DeliveryConfirmed`

## cancel()
Refunds the buyer.
- Only callable by the buyer
- Requires that funds have been deposited
- Marks the escrow as completed
- Emits `Cancelled`

# Security Notes
The original version of this exercise used `payable(recipient).transfer(amount)` to move funds.
`transfer()` forwards a fixed 2300 gas stipend, which is enough for a plain EOA but can fail
for a smart-contract wallet (e.g. a multisig) with a non-trivial `receive()`/`fallback()`,
permanently locking funds in the contract. This version replaces it with
`call{value: amount}("")` plus an explicit success check, which is the current best practice
for ETH transfers in Solidity >=0.8.

The constructor now also rejects `address(0)` for `buyer` and `seller`, preventing a deployment
that could brick the escrow before any funds are even deposited.

# Tech
- Solidity 0.8.24
- Remix IDE

# Possible Improvements
- Add an arbitrator role
- Introduce deadlines for automatic refunds
- Support ERC20 tokens instead of ETH
- Add a Foundry test suite (unit + fuzz) covering access control and the funded/unfunded paths

# Author
Based on a shared exercise from the Blockchain Accelerator program.
Security hardening (safe ETH transfer, custom errors, immutables, zero-address checks,
events) by Alex Zambrano.

# License
LGPL-3.0-only
