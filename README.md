# ROSCA Smart Contract

A **Rotating Savings and Credit Association (ROSCA)** implemented as a Move smart contract on the IOTA blockchain.

![ROSCA Smart Contract](Screenshot_2025-12-14_17-16-30.png)

## Overview

ROSCA is a traditional savings mechanism where a group of participants contribute a fixed amount to a shared pool. After a predetermined period, one participant is selected to receive the entire pool. This smart contract implements a simplified version of this concept on the IOTA blockchain.

## Deployment

| Network | Package ID |
|---------|------------|
| IOTA | `0xba6c22d9b68c0f5979fe75e2c1686f8fbe6b7ac5e28b1fe5c6aaff5b54b4ba0e` |

## Features

- **Fixed Participation**: Supports up to 2 participants per ROSCA cycle
- **Time-locked Distribution**: Funds can only be distributed after a specified time period
- **Shared Object**: ROSCA pool is shared across all participants
- **Random Winner Selection**: Uses pseudo-random selection to determine the winner (demo purposes only)

## Contract Structure

### Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `MAX_PARTICIPANTS` | 2 | Maximum number of participants allowed |

### Error Codes

| Error | Code | Description |
|-------|------|-------------|
| `E_ALREADY_COMPLETED` | 1 | ROSCA has already been completed |
| `E_ROSCA_FULL` | 2 | Maximum participants already joined |
| `E_INVALID_AMOUNT` | 3 | Invalid deposit amount |

### Data Structures

#### Rosca

```move
public struct Rosca has key, store {
    id: UID,
    deposit_amount: u64,
    participants: vector<address>,
    pool: Balance<IOTA>,
    completed: bool,
    distribute_after_time: u64,
}
```

## Functions

### `create_rosca`

Creates a new ROSCA pool.

```move
public fun create_rosca(
    deposit_amount: u64,
    clock: &Clock,
    ctx: &mut TxContext
)
```

**Parameters:**
- `deposit_amount`: The required deposit amount for each participant
- `clock`: Reference to the IOTA Clock object for timestamp
- `ctx`: Transaction context

**Behavior:**
- Creates a new shared ROSCA object
- Sets distribution time to 7 milliseconds after creation (demo value)
- Initializes empty participant list and zero balance pool

---

### `join`

Allows a user to join an existing ROSCA by depositing funds.

```move
public fun join(
    rosca: &mut Rosca,
    payment: Coin<IOTA>,
    ctx: &mut TxContext
)
```

**Parameters:**
- `rosca`: Mutable reference to the ROSCA object
- `payment`: IOTA coin to deposit
- `ctx`: Transaction context

**Behavior:**
- Validates ROSCA is not completed
- Validates participant limit not reached
- Records sender's address as participant
- Adds payment to the pool

**Errors:**
- `E_ALREADY_COMPLETED`: If ROSCA has already distributed funds
- `E_ROSCA_FULL`: If maximum participants already joined

---

### `distribute`

Distributes the pool to a randomly selected winner.

```move
public fun distribute(
    rosca: &mut Rosca,
    clock: &Clock,
    ctx: &mut TxContext
)
```

**Parameters:**
- `rosca`: Mutable reference to the ROSCA object
- `clock`: Reference to the IOTA Clock object
- `ctx`: Transaction context

**Behavior:**
- Checks if distribution time has passed
- Selects a pseudo-random winner from participants
- Transfers entire pool to the winner
- Marks ROSCA as completed

**Errors:**
- `E_ALREADY_COMPLETED`: If distribution time has not been reached

## Usage Example

### 1. Create a ROSCA

```bash
iota client call --package 0xba6c22d9b68c0f5979fe75e2c1686f8fbe6b7ac5e28b1fe5c6aaff5b54b4ba0e --module simple_rosca --function create_rosca \
  --args <DEPOSIT_AMOUNT> <CLOCK_OBJECT_ID>
```

### 2. Join the ROSCA

```bash
iota client call --package 0xba6c22d9b68c0f5979fe75e2c1686f8fbe6b7ac5e28b1fe5c6aaff5b54b4ba0e --module simple_rosca --function join \
  --args <ROSCA_OBJECT_ID> <COIN_OBJECT_ID>
```

### 3. Distribute Funds

```bash
iota client call --package 0xba6c22d9b68c0f5979fe75e2c1686f8fbe6b7ac5e28b1fe5c6aaff5b54b4ba0e --module simple_rosca --function distribute \
  --args <ROSCA_OBJECT_ID> <CLOCK_OBJECT_ID>
```

## Building

```bash
iota move build
```

## Testing

```bash
iota move test
```

## Dependencies

- IOTA Framework (standard library)
  - `iota::coin`
  - `iota::balance`
  - `iota::iota`
  - `iota::transfer`
  - `iota::tx_context`
  - `iota::object`
  - `iota::clock`

## Security Considerations

⚠️ **WARNING**: This is a demonstration contract and should not be used in production without modifications.

### Known Limitations

1. **Pseudo-random Selection**: The winner selection uses transaction digest which is predictable and can be manipulated by miners/validators. For production use, consider using IOTA's VRF (Verifiable Random Function) or other secure randomness sources.

2. **No Deposit Validation**: The deposit amount validation is currently commented out (`//assert!(coin::value(&payment) == rosca.deposit_amount, E_INVALID_AMOUNT)`).

3. **Fixed Time Period**: The distribution time is hardcoded to 7 milliseconds after creation (line 46: `distribute_after_time: time_now + 7`). This should be a configurable parameter in production.

4. **No Refund Mechanism**: There's no way for participants to withdraw their funds before distribution.

5. **No Access Control**: Any address can call the `distribute` function once the time condition is met.

## License

See [Move.toml](./Move.toml) for license information.

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.
