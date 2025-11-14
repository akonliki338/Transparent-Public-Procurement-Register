# 🏛️ Transparent Public Procurement Register

A Clarity smart contract for transparent, tamper-proof public procurement management on the Stacks blockchain. Track tenders, bids, and payments with complete audit transparency.

## ✨ Features

- 📋 **Tender Management**: Create and manage public procurement tenders
- 💰 **Bid Submission**: Submit competitive bids with proposals
- 🏆 **Award Process**: Transparent tender awarding system  
- 💳 **Payment Tracking**: Immutable payment records
- 🔍 **Full Audit Trail**: Complete transparency for public oversight

## 🚀 Quick Start

### Deploy Contract
```bash
clarinet deploy
```

### Create a Tender
```clarity
(contract-call? .Transparent-Public-Procurement-Register create-tender 
  "Road Construction Project" 
  "Build 5km road connecting villages" 
  u1000000 
  u1000)
```

### Submit a Bid
```clarity
(contract-call? .Transparent-Public-Procurement-Register submit-bid 
  u1 
  u900000 
  "High quality construction with 2-year warranty")
```

### Award Tender
```clarity
(contract-call? .Transparent-Public-Procurement-Register award-tender 
  u1 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Record Payment
```clarity
(contract-call? .Transparent-Public-Procurement-Register record-payment 
  u1 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  u450000 
  "First milestone payment")
```

## 📖 Contract Functions

### Public Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `create-tender` | Create new procurement tender | title, description, budget, deadline |
| `submit-bid` | Submit bid for tender | tender-id, amount, proposal |
| `award-tender` | Award tender to winner | tender-id, winner |
| `record-payment` | Record payment to contractor | tender-id, recipient, amount, description |
| `close-tender` | Close tender without awarding | tender-id |

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-tender` | Get tender details | Tender data |
| `get-bid` | Get bid details | Bid data |
| `get-payment` | Get payment record | Payment data |
| `get-tender-bid` | Get specific bid for tender | Bid data |
| `get-next-tender-id` | Get next tender ID | uint |

## 🔐 Security Features

- ✅ Only tender creators can award or close tenders
- ✅ Bids cannot exceed tender budget
- ✅ No duplicate bids from same bidder
- ✅ Time-based tender validation
- ✅ Immutable audit trail

## 📊 Data Structures

### Tender
```clarity
{
  title: string-ascii 100,
  description: string-ascii 500,
  budget: uint,
  deadline: uint,
  status: string-ascii 20,
  winner: optional principal,
  created-by: principal,
  created-at: uint
}
```

### Bid
```clarity
{
  tender-id: uint,
  bidder: principal,
  amount: uint,
  proposal: string-ascii 500,
  submitted-at: uint
}
```

### Payment
```clarity
{
  tender-id: uint,
  recipient: principal,
  amount: uint,
  description: string-ascii 200,
  paid-at: uint,
  paid-by: principal
}
```

## 🛠️ Development

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- [Node.js](https://nodejs.org/)

### Setup
```bash
git clone https://github.com/akonliki338/Transparent-Public-Procurement-Register
cd Transparent-Public-Procurement-Register
clarinet check
```

### Testing
```bash
clarinet test
```

## 🌐 Use Cases

- 🏗️ **Government Contracts**: Municipal construction projects
- 📚 **Public Services**: Library, school, hospital procurement  
- 🚚 **Supply Chain**: Government supply purchases
- 🔧 **Maintenance**: Public infrastructure maintenance
- 💡 **Technology**: IT services and equipment procurement

## 📄 License

MIT License - See LICENSE file for details.

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

---

*Building transparent governance through blockchain technology* 🌟
