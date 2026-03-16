# Sui Move Developer Portfolio

This repository contains a professional collection of 3 smart contract projects developed for the **SuiHub Developer Bootcamp**. All projects are written using the **Sui Move 2024 Edition** syntax and follow the latest best practices for object-centric design and security.

## 🚀 Projects Overview

| Project | Description | Core Sui Concepts |
| :--- | :--- | :--- |
| **1. Decentralized Escrow** | A secure trade lock between two parties. | Shared Objects, Balance/Coin management |
| **2. Dynamic Dev Profile** | An evolving NFT representing a developer's stats. | Owned Objects, Sui Display, Events |
| **3. Loyalty Coin (MYC)** | A native fungible token with mint/burn logic. | One-Time Witness (OTW), TreasuryCap |

---

## 🛠 Project Details

### 1. Decentralized Escrow (`sui_escrow`)
A contract that facilitates secure, trustless swaps between users.
* **Shared Objects:** Uses the shared object pattern to allow multiple participants (buyer, beneficiary, arbiter) to interact with the same escrow state.
* **Storage Efficiency:** Implements `sui::balance::Balance` instead of `sui::coin::Coin` for internal storage to optimize gas and space.
* **Access Control:** Implements role-based access control (RBAC) ensuring only the designated arbiter can approve funds.

### 2. Dynamic Developer Profile (`developer_profile`)
A dynamic NFT that tracks developer experience points and levels up on-chain.
* **Owned Objects:** Demonstrates the ownership model where users have full control over their profile objects.
* **Sui Display Standard:** Implements the Display pattern to provide high-quality metadata for wallets, featuring dynamic robot avatars via the Dicebear API.
* **State Mutation:** Uses mutable references (`&mut`) to update level and project counts as the developer progresses.

### 3. Custom Loyalty Coin (`my_coin`)
A native fungible token implementation following the Sui Coin standard.
* **One-Time Witness (OTW):** Implements the OTW pattern to guarantee a unique currency supply on-chain.
* **Treasury Management:** Utilizes the `TreasuryCap` capability to strictly control minting and burning permissions.
* **Advanced Testing:** Includes test scenarios for supply tracking, splitting coins, and burning tokens.

---

## 🧪 How to Test
Each project is fully tested using the `sui::test_scenario` framework. All tests pass with zero warnings.

To run the test suite for any project, navigate to the specific directory and run:
```bash
sui move test

