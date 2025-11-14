use starknet::ContractAddress;
use starknet::storage::{StoragePointerReadAccess, StoragePointerWriteAccess, StorageMapReadAccess, StorageMapWriteAccess, Map};

#[starknet::interface]
trait IStudentRegistry<TContractState> {
    fn add_student(
        ref self: TContractState,
        student_id: u256,
        name: felt252,
        age: u8,
        grade: felt252
    );
    fn remove_student(ref self: TContractState, student_id: u256);
    fn update_student(
        ref self: TContractState,
        student_id: u256,
        name: felt252,
        age: u8,
        grade: felt252
    );
    fn get_student(self: @TContractState, student_id: u256) -> Student;
    fn get_student_count(self: @TContractState) -> u256;
    fn student_exists(self: @TContractState, student_id: u256) -> bool;
}

#[derive(Drop, Serde, starknet::Store)]
struct Student {
    id: u256,
    name: felt252,
    age: u8,
    grade: felt252,
    is_active: bool,
}

#[starknet::contract]
mod StudentRegistry {
    use super::Student;
    use starknet::ContractAddress;
    use starknet::storage::{StoragePointerReadAccess, StoragePointerWriteAccess, StorageMapReadAccess, StorageMapWriteAccess, Map};

    #[storage]
    struct Storage {
        students: Map<u256, Student>,
        student_count: u256,
        owner: ContractAddress,
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    enum Event {
        StudentAdded: StudentAdded,
        StudentRemoved: StudentRemoved,
        StudentUpdated: StudentUpdated,
    }

    #[derive(Drop, starknet::Event)]
    struct StudentAdded {
        student_id: u256,
        name: felt252,
    }

    #[derive(Drop, starknet::Event)]
    struct StudentRemoved {
        student_id: u256,
    }

    #[derive(Drop, starknet::Event)]
    struct StudentUpdated {
        student_id: u256,
        name: felt252,
    }

    #[constructor]
    fn constructor(ref self: ContractState, owner: ContractAddress) {
        self.owner.write(owner);
        self.student_count.write(0);
    }

    #[abi(embed_v0)]
    impl StudentRegistryImpl of super::IStudentRegistry<ContractState> {
        fn add_student(
            ref self: ContractState,
            student_id: u256,
            name: felt252,
            age: u8,
            grade: felt252
        ) {
            // Check if student already exists
            let existing_student = self.students.read(student_id);
            assert(!existing_student.is_active, 'Student already exists');

            // Create new student
            let student = Student {
                id: student_id,
                name: name,
                age: age,
                grade: grade,
                is_active: true,
            };

            // Store student and increment count
            self.students.write(student_id, student);
            let current_count = self.student_count.read();
            self.student_count.write(current_count + 1);

            // Emit event
            self.emit(StudentAdded { student_id: student_id, name: name });
        }

        fn remove_student(ref self: ContractState, student_id: u256) {
            let mut student = self.students.read(student_id);
            assert(student.is_active, 'Student does not exist');

            // Create updated student with inactive status
            let updated_student = Student {
                id: student.id,
                name: student.name,
                age: student.age,
                grade: student.grade,
                is_active: false,
            };
            self.students.write(student_id, updated_student);

            // Decrement count
            let current_count = self.student_count.read();
            self.student_count.write(current_count - 1);

            // Emit event
            self.emit(StudentRemoved { student_id: student_id });
        }

        fn update_student(
            ref self: ContractState,
            student_id: u256,
            name: felt252,
            age: u8,
            grade: felt252
        ) {
            let mut student = self.students.read(student_id);
            assert(student.is_active, 'Student does not exist');

            // Create updated student
            let updated_student = Student {
                id: student.id,
                name: name,
                age: age,
                grade: grade,
                is_active: student.is_active,
            };
            self.students.write(student_id, updated_student);

            // Emit event
            self.emit(StudentUpdated { student_id: student_id, name: name });
        }

        fn get_student(self: @ContractState, student_id: u256) -> Student {
            let student = self.students.read(student_id);
            assert(student.is_active, 'Student does not exist');
            student
        }

        fn get_student_count(self: @ContractState) -> u256 {
            self.student_count.read()
        }

        fn student_exists(self: @ContractState, student_id: u256) -> bool {
            let student = self.students.read(student_id);
            student.is_active
        }
    }
}