# Student Registry Smart Contract

A Cairo smart contract for managing student records in a classroom on Starknet.

## Overview

This smart contract implements a simple student registry system with full CRUD (Create, Read, Update, Delete) operations. It's designed for managing student information in the context of a single class at an imaginary school.

## Features

- ✅ **Add Students**: Register new students with unique IDs
- ✅ **Remove Students**: Soft delete students from the registry
- ✅ **Update Student Details**: Modify existing student information
- ✅ **Get Student Information**: Retrieve details of specific students
- ✅ **Get Student Count**: Track the total number of active students
- ✅ **Student Existence Check**: Verify if a student is registered

## Student Data Structure

Each student record contains:
- `id` (u256): Unique identifier
- `name` (felt252): Student's name
- `age` (u8): Student's age (0-255)
- `grade` (felt252): Current grade/class
- `is_active` (bool): Status flag (active/inactive)

## Tech Stack

- **Language**: Cairo 2.6.3+
- **Package Manager**: Scarb
- **Network**: Starknet Sepolia Testnet
- **Deployment Tool**: Ankh / Starkli

## Prerequisites

Before you begin, ensure you have the following installed:

1. **Scarb** - Cairo package manager
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf https://docs.swmansion.com/scarb/install.sh | sh
   ```

2. **Starkli** - Starknet CLI tool
   ```bash
   curl https://get.starkli.sh | sh
   starkliup
   ```

3. **Git** - Version control
   ```bash
   git --version
   ```

## Installation

1. Clone the repository:
   ```bash
   git clone <YOUR_REPO_URL>
   cd student-registry
   ```

2. Build the contract:
   ```bash
   scarb build
   ```

## Project Structure

```
student-registry/
├── src/
│   └── lib.cairo          # Main contract code
├── Scarb.toml             # Project configuration
├── contract.md            # Deployment details (class hash & address)
├── README.md              # This file
└── target/                # Build artifacts (generated)
```

## Deployment

### Step 1: Build
```bash
scarb build
```

### Step 2: Declare (Get Class Hash)
```bash
starkli declare target/dev/student_registry_StudentRegistry.contract_class.json \
  --network sepolia \
  --account <YOUR_ACCOUNT> \
  --keystore <YOUR_KEYSTORE>
```

Save the class hash returned from this command.

### Step 3: Deploy
```bash
starkli deploy <CLASS_HASH> <OWNER_ADDRESS> \
  --network sepolia \
  --account <YOUR_ACCOUNT> \
  --keystore <YOUR_KEYSTORE>
```

Save the contract address returned from this command.

### Step 4: Update contract.md
Add your class hash and contract address to `contract.md`.

## Usage Examples

### Adding a Student

```bash
# Add student with ID=1, name="John", age=18, grade="Grade10"
starkli invoke <CONTRACT_ADDRESS> add_student \
  1 \
  0x4a6f686e \
  18 \
  0x4772616465313020 \
  --network sepolia
```

### Getting Student Details

```bash
starkli call <CONTRACT_ADDRESS> get_student 1 --network sepolia
```

### Updating Student Information

```bash
# Update student ID=1 with new information
starkli invoke <CONTRACT_ADDRESS> update_student \
  1 \
  0x4a616e65 \
  19 \
  0x4772616465313120 \
  --network sepolia
```

### Getting Student Count

```bash
starkli call <CONTRACT_ADDRESS> get_student_count --network sepolia
```

### Removing a Student

```bash
starkli invoke <CONTRACT_ADDRESS> remove_student 1 --network sepolia
```

### Checking if Student Exists

```bash
starkli call <CONTRACT_ADDRESS> student_exists 1 --network sepolia
```

## Converting Strings to Felt252

Cairo uses felt252 for short strings. Here's how to convert:

**Python helper:**
```python
def string_to_felt(text):
    return '0x' + text.encode('utf-8').hex()

# Examples:
print(string_to_felt("John"))      # 0x4a6f686e
print(string_to_felt("Grade10"))   # 0x4772616465313020
```

**Online tools:**
- https://www.stark-utils.xyz/converter

## Events

The contract emits the following events:

- `StudentAdded`: When a new student is registered
- `StudentRemoved`: When a student is removed
- `StudentUpdated`: When student details are modified

## Security Features

- Owner-based access control
- Duplicate student prevention
- Existence checks before operations
- Soft delete (preserves data integrity)

## Testing

Run tests (if implemented):
```bash
scarb test
```

## Deployment Details

See [contract.md](./contract.md) for:
- Class Hash
- Contract Address
- Network information
- Deployment date

## Resources

- [Cairo Book](https://book.cairo-lang.org/)
- [Starknet Documentation](https://docs.starknet.io/)
- [Scarb Documentation](https://docs.swmansion.com/scarb)
- [Starkli Book](https://book.starkli.rs/)

## License

MIT License

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Support

For issues and questions:
- Open an issue in this repository
- Check Starknet Discord community

## Author

Joseph Chukwuebuka 

---

**Note**: This contract is deployed on Starknet Sepolia testnet for educational purposes.