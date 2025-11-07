# 💸 SplitBill — Ethereum Bill Splitting Smart Contract

A simple and secure Ethereum smart contract that allows a group of users to **split a bill equally** and pay their respective share in ETH.  
The contract ensures fairness: each user pays *exactly* their assigned share, and only the **owner** can withdraw funds once the bill is fully paid.

---

## ✨ Features

- **Automatic equal bill splitting** — Bill is divided equally among all participants
- **Owner-controlled setup** — Only the contract owner can assign user addresses
- **User-specific payment tracking** — Each user can only pay their designated share
- **Secure balance withdrawal** — Owner withdraws only when the entire bill is settled
- **Events emitted** — Useful for off-chain tracking and frontend integration
- **Protection against duplicates** — Prevents same address from being added twice
- **One-time address assignment** — Addresses cannot be changed after initial setup

---

## 🛠️ How It Works

### 1️⃣ Deploy Contract

```solidity
constructor(uint256 _totalBill, uint256 _totalUsers)
```

**Parameters:**
- `_totalBill`: Total ETH amount expected (in wei)
- `_totalUsers`: Number of people sharing the bill

**Example:**
```solidity
// Deploy with 1 ETH bill split among 4 users
new SplitBill(1000000000000000000, 4)
// Each user owes: 0.25 ETH
```

⚠️ **Note:** The bill must be evenly divisible by the number of users (no remainder).

---

### 2️⃣ Register Participants

```solidity
function setAddresses(address[] memory _userAddresses) public onlyOwner
```

**Requirements:**
- ✅ Can only be called **once**
- ✅ Can only be executed by the **owner**
- ✅ Must provide exact number of addresses (matching `totalUsers`)
- ✅ Rejects invalid (`address(0)`) or duplicate addresses

**Example:**
```solidity
setAddresses([
    0x1234...,
    0x5678...,
    0x9abc...,
    0xdef0...
])
```

---

### 3️⃣ User Payment

```solidity
function payBill() public payable
```

**Requirements:**
- ✅ User must be in the registered list
- ✅ Must send **exact** amount (their share)
- ✅ Can only pay once

**Example:**
```javascript
// If bill per user is 0.25 ETH
await contract.payBill({ value: ethers.parseEther("0.25") })
```

---

### 4️⃣ Owner Withdrawal

```solidity
function withdraw() public onlyOwner
```

**Requirements:**
- ✅ Can only be called by **owner**
- ✅ Only works when **entire bill is paid**
- ✅ Transfers all collected funds to owner

**Example:**
```solidity
withdraw() // Sends 1 ETH to owner after all 4 users pay
```

---

## 🔐 Security Features

| Feature | Protection |
|---------|-----------|
| `onlyOwner` modifier | Restricts critical functions to contract deployer |
| Address validation | Prevents invalid/duplicate addresses |
| One-time setup | Addresses cannot be changed after assignment |
| Exact payment check | Users must pay precise amount (no more, no less) |
| Payment tracking | Prevents users from paying twice |
| Immutable owner | Owner address cannot be changed |

---

## 📡 Events

The contract emits events for transparency and frontend integration:

| Event | Emitted When | Parameters |
|-------|-------------|-----------|
| `totalBillAssigned` | Bill share assigned to user | `address payer, uint256 amount` |
| `totalBillPaid` | User successfully pays | `address payer, uint256 amount, Status status` |

**Example usage in frontend:**
```javascript
contract.on("totalBillPaid", (payer, amount, status) => {
    console.log(`${payer} paid ${amount} wei`);
});
```

---

## 📊 Status Check

Call the view function to check bill status:

```solidity
function getBillStatus() public view returns (
    uint256 total,
    uint256 perPerson,
    uint256 collected,
    uint256 remaining
)
```

**Returns:**

| Field | Description |
|-------|------------|
| `total` | Total bill value (wei) |
| `perPerson` | Amount each user must pay (wei) |
| `collected` | ETH collected so far (wei) |
| `remaining` | Unpaid amount (wei) |

**Example:**
```javascript
const status = await contract.getBillStatus();
console.log(`Collected: ${status.collected} / ${status.total}`);
```

---

## 🧪 Testing Example

### Scenario: Splitting dinner bill among 4 friends

```solidity
// 1. Deploy contract
SplitBill contract = new SplitBill(1 ether, 4);

// 2. Owner assigns participants
address[] memory users = [alice, bob, charlie, david];
contract.setAddresses(users);

// 3. Each user pays their share (0.25 ETH)
// Alice pays
vm.prank(alice);
contract.payBill{value: 0.25 ether}();

// Bob pays
vm.prank(bob);
contract.payBill{value: 0.25 ether}();

// Charlie pays
vm.prank(charlie);
contract.payBill{value: 0.25 ether}();

// David pays
vm.prank(david);
contract.payBill{value: 0.25 ether}();

// 4. Check status
(uint256 total, , uint256 collected, uint256 remaining) = contract.getBillStatus();
assert(collected == total); // All paid!
assert(remaining == 0);

// 5. Owner withdraws
contract.withdraw(); // Owner receives 1 ETH
```

---

## 📁 Project Structure

```
.
├── contracts/
│   └── SplitBill.sol          # Main smart contract
├── test/
│   └── SplitBill.test.js      # Unit tests
├── scripts/
│   └── deploy.js              # Deployment script
└── README.md                  # This file
```

---

## 🚀 Deployment

### Using Remix IDE
1. Open [Remix IDE](https://remix.ethereum.org/)
2. Create new file `SplitBill.sol`
3. Paste contract code
4. Compile with Solidity `^0.8.2`
5. Deploy with constructor parameters:
   - `_totalBill`: e.g., `1000000000000000000` (1 ETH)
   - `_totalUsers`: e.g., `4`

### Using Hardhat
```bash
npx hardhat compile
npx hardhat run scripts/deploy.js --network sepolia
```

---

## 💡 Use Cases

- 🍕 **Restaurant bills** — Split dinner costs among friends
- 🏠 **Shared rent** — Roommates paying monthly rent
- ✈️ **Group trips** — Splitting travel expenses
- 🎁 **Gift pooling** — Collecting money for group gifts
- 📦 **Shared subscriptions** — Splitting service costs

---

## 🔮 Future Enhancements

- [ ] Support for **custom splits** (not equal distribution)
- [ ] **Refund functionality** for overpayment
- [ ] **Deadline enforcement** with time locks
- [ ] **Partial payment** support
- [ ] **Frontend UI** with Web3 wallet integration
- [ ] **Multi-currency** support (ERC-20 tokens)
- [ ] **Receipt generation** with NFTs
- [ ] **Recurring bills** (subscription model)

---

## 📄 License

```
SPDX-License-Identifier: MIT
```

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

