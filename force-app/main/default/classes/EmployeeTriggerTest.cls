@isTest
private class EmployeeTriggerTest {

    // Test 1: Valid Employee Insert
    @isTest
    static void testValidEmployeeInsert() {

        Employee__c emp = new Employee__c(
            Name = 'Dilip',
            Email__c = 'dilip@example.com',
            Department__c = 'Finance',
            Status__c = 'Active',
            Salary__c = 50000,
            Joining_Date__c = Date.today()
        );

        Test.startTest();
        insert emp;
        Test.stopTest();

        Employee__c result = [
            SELECT Name, Email__c, Department__c,
                   Status__c, Salary__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        System.assertEquals('Dilip', result.Name);
        System.assertEquals('Finance', result.Department__c);
        System.assertEquals('Active', result.Status__c);
        System.assertEquals(50000, result.Salary__c);
    }


    // Test 2: Default Department
    @isTest
    static void testDefaultDepartment() {

        Employee__c emp = new Employee__c(
            Name = 'Employee 2',
            Email__c = 'employee2@example.com',
            Salary__c = 40000,
            Joining_Date__c = Date.today()
        );

        Test.startTest();
        insert emp;
        Test.stopTest();

        Employee__c result = [
            SELECT Department__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        System.assertEquals('IT', result.Department__c);
    }


    // Test 3: Default Status
    @isTest
    static void testDefaultStatus() {

        Employee__c emp = new Employee__c(
            Name = 'Employee 3',
            Email__c = 'employee3@example.com',
            Salary__c = 45000,
            Joining_Date__c = Date.today()
        );

        Test.startTest();
        insert emp;
        Test.stopTest();

        Employee__c result = [
            SELECT Status__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        System.assertEquals('Active', result.Status__c);
    }


    // Test 4: Negative Salary
    @isTest
    static void testNegativeSalary() {

        Employee__c emp = new Employee__c(
            Name = 'Employee 4',
            Email__c = 'employee4@example.com',
            Salary__c = -5000,
            Joining_Date__c = Date.today()
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(emp, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());

        System.assert(
            result.getErrors()[0].getMessage()
                .contains('Salary cannot be negative.')
        );
    }


    // Test 5: Future Joining Date
    @isTest
    static void testFutureJoiningDate() {

        Employee__c emp = new Employee__c(
            Name = 'Employee 5',
            Email__c = 'employee5@example.com',
            Salary__c = 50000,
            Joining_Date__c = Date.today().addDays(10)
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(emp, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());

        System.assert(
            result.getErrors()[0].getMessage()
                .contains('Joining date cannot be in the future.')
        );
    }


    // Test 6: Valid Salary Update
    @isTest
    static void testValidSalaryUpdate() {

        Employee__c emp = new Employee__c(
            Name = 'Employee 6',
            Email__c = 'employee6@example.com',
            Salary__c = 30000,
            Joining_Date__c = Date.today()
        );

        insert emp;

        emp.Salary__c = 60000;

        Test.startTest();
        update emp;
        Test.stopTest();

        Employee__c result = [
            SELECT Salary__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        System.assertEquals(60000, result.Salary__c);
    }


    // Test 7: Invalid Salary Update
    @isTest
    static void testInvalidSalaryUpdate() {

        Employee__c emp = new Employee__c(
            Name = 'Employee 7',
            Email__c = 'employee7@example.com',
            Salary__c = 40000,
            Joining_Date__c = Date.today()
        );

        insert emp;

        emp.Salary__c = -10000;

        Test.startTest();
        Database.SaveResult result = Database.update(emp, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());

        System.assert(
            result.getErrors()[0].getMessage()
                .contains('Salary cannot be negative.')
        );
    }


    // Test 8: Zero Salary
    @isTest
    static void testZeroSalary() {

        Employee__c emp = new Employee__c(
            Name = 'Employee 8',
            Email__c = 'employee8@example.com',
            Salary__c = 0,
            Joining_Date__c = Date.today()
        );

        Test.startTest();
        insert emp;
        Test.stopTest();

        Employee__c result = [
            SELECT Salary__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        System.assertEquals(0, result.Salary__c);
    }


    // Test 9: Bulk Employee Insert
    @isTest
    static void testBulkEmployeeInsert() {

        List<Employee__c> employees = new List<Employee__c>();

        for (Integer i = 0; i < 200; i++) {

            employees.add(new Employee__c(
                Name = 'Bulk Employee ' + i,
                Email__c = 'bulkemployee' + i + '@example.com',
                Salary__c = 50000,
                Joining_Date__c = Date.today()
            ));
        }

        Test.startTest();
        insert employees;
        Test.stopTest();

        Set<Id> employeeIds = new Set<Id>();

        for (Employee__c emp : employees) {
            employeeIds.add(emp.Id);
        }

        List<Employee__c> results = [
            SELECT Department__c, Status__c
            FROM Employee__c
            WHERE Id IN :employeeIds
        ];

        System.assertEquals(200, results.size());

        for (Employee__c emp : results) {

            System.assertEquals('IT', emp.Department__c);
            System.assertEquals('Active', emp.Status__c);
        }
    }


    // Test 10: Maximum Salary Validation
    @isTest
    static void testMaximumSalary() {

        Employee__c emp = new Employee__c(
            Name = 'Employee 10',
            Email__c = 'employee10@example.com',
            Salary__c = 1000001,
            Joining_Date__c = Date.today()
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(emp, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());

        System.assert(
            result.getErrors()[0].getMessage()
                .contains('Salary cannot exceed 1000000.')
        );
    }


    // Test 11: Management Department Assignment
    @isTest
    static void testManagementDepartment() {

        Employee__c emp = new Employee__c(
            Name = 'Employee 11',
            Email__c = 'employee11@example.com',
            Department__c = 'Finance',
            Salary__c = 100000,
            Joining_Date__c = Date.today()
        );

        Test.startTest();
        insert emp;
        Test.stopTest();

        Employee__c result = [
            SELECT Department__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        System.assertEquals(
            'Management',
            result.Department__c
        );
    }


    // Test 12: Maximum Allowed Salary Boundary
    @isTest
    static void testSalaryBoundary() {

        Employee__c emp = new Employee__c(
            Name = 'Employee 12',
            Email__c = 'employee12@example.com',
            Salary__c = 1000000,
            Joining_Date__c = Date.today()
        );

        Test.startTest();
        insert emp;
        Test.stopTest();

        Employee__c result = [
            SELECT Salary__c, Department__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        System.assertEquals(1000000, result.Salary__c);

        System.assertEquals(
            'Management',
            result.Department__c
        );
    }
}