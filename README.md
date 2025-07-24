# 📚 StoryWorld DAO

> A decentralized autonomous organization for collaborative storytelling on Stacks blockchain

## 🌟 Overview

StoryWorld DAO empowers community members to shape narratives together through democratic governance. Members submit plot ideas and vote on story direction using governance tokens, creating an immersive collaborative storytelling experience.

## ✨ Features

- 🎭 **Story Proposals**: Submit plot ideas and story directions
- 🗳️ **Democratic Voting**: Vote on proposals using governance tokens
- 🪙 **Governance Tokens**: STORY tokens represent voting power
- ⏰ **Time-bound Voting**: Proposals have configurable voting periods
- 🔒 **Secure Execution**: Only passed proposals can be executed
- 👥 **Token Delegation**: Delegate voting power to trusted members

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testing

### Installation

```bash
git clone <repository-url>
cd StoryWorld-DAO
clarinet console
```

## 🎮 Usage

### Initialize the Contract

```clarity
(contract-call? .StoryWorld-DAO initialize)
```

### Mint Governance Tokens

```clarity
(contract-call? .StoryWorld-DAO mint-tokens 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1000)
```

### Submit a Story Proposal

```clarity
(contract-call? .StoryWorld-DAO submit-proposal 
    u"Dragon's Return" 
    u"The ancient dragon awakens from its century-long slumber, bringing both wonder and terror to our peaceful village. Should we attempt diplomacy or prepare for battle?" 
    u144) ;; 144 blocks voting period
```

### Vote on Proposals

```clarity
;; Vote in favor
(contract-call? .StoryWorld-DAO vote u1 true)

;; Vote against
(contract-call? .StoryWorld-DAO vote u1 false)
```

### Execute Passed Proposals

```clarity
(contract-call? .StoryWorld-DAO execute-proposal u1)
```

## 🔍 Read-Only Functions

### Check Proposal Status

```clarity
(contract-call? .StoryWorld-DAO get-proposal u1)
(contract-call? .StoryWorld-DAO is-proposal-passed u1)
```

### Check Voting Power

```clarity
(contract-call? .StoryWorld-DAO get-voting-power 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Contract Information

```clarity
(contract-call? .StoryWorld-DAO get-contract-info)
```

## 📋 Contract Functions

| Function | Type | Description |
|----------|------|-------------|
| `initialize` | Public | Initialize contract and mint initial tokens |
| `mint-tokens` | Public | Mint governance tokens (owner only) |
| `submit-proposal` | Public | Submit new story proposal |
| `vote` | Public | Vote on proposals with governance tokens |
| `execute-proposal` | Public | Execute passed proposals |
| `delegate-tokens` | Public | Transfer tokens to another member |
| `get-proposal` | Read-Only | Get proposal details |
| `get-voting-power` | Read-Only | Check member's voting power |
| `is-proposal-passed` | Read-Only | Check if proposal passed |

## 🎯 Example Scenarios

### 📖 Story Continuation Vote

```clarity
;; Member submits next chapter proposal
(contract-call? .StoryWorld-DAO submit-proposal 
    u"The Mysterious Stranger" 
    u"A hooded figure arrives at the tavern with urgent news about the approaching army. Do we trust this stranger or turn them away?" 
    u100)

;; Community votes on the direction
(contract-call? .StoryWorld-DAO vote u2 true)
```

### 🏛️ Character Development Decision

```clarity
;; Proposal for character arc
(contract-call? .StoryWorld-DAO submit-proposal 
    u"Hero's Dilemma" 
    u"Our protagonist faces a moral choice: save the village but lose their magical powers, or keep their powers but let the village fall. What should they choose?" 
    u200)
```

## 🛡️ Security Features

- ✅ Owner-only token minting
- ✅ One vote per member per proposal
- ✅ Token balance verification
- ✅ Voting period enforcement
- ✅ Execution restrictions

## 🎨 Token Details

- **Name**: StoryWorld
- **Symbol**: STORY
- **Decimals**: 6
- **Type**: SIP-010 Fungible Token

## 🧪 Testing

```bash
clarinet test
```

## 📄 License

MIT License - Build amazing stories together!

---

*Let's write the future, one vote at a time* ✨📚
