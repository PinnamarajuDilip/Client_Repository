@isTest
private class EmployeeTriggerTest {

    // Test 1: Valid employee insertion
    @isTest
    static void testValidEmployeeInsert() {

        Employee__c emp = new Employee__c(
            Name = 'Dilip',
            Department__c = 'Finance',
            Salary__c = 50000,
            Status__c = 'Active',
            Joining_Date__c = Date.today()
        );

        insert emp;

        System.assertNotEquals(null, emp.Id);
    }

    // Test 2: Default department
    @isTest
    static void testDefaultDepartment() {

        Employee__c emp = new Employee__c(
            Name = 'Employee One'
        );

        insert emp;

        emp = [
            SELECT Department__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        System.assertEquals('IT', emp.Department__c);
    }

    // Test 3: Default status
    @isTest
    static void testDefaultStatus() {

        Employee__c emp = new Employee__c(
            Name = 'Employee Two'
        );

        insert emp;

        emp = [
            SELECT Status__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        System.assertEquals('Active', emp.Status__c);
    }

    // Test 4: Negative salary
    @isTest
    static void testNegativeSalary() {

        Employee__c emp = new Employee__c(
            Name = 'Employee Three',
            Salary__c = -5000
        );

        Database.SaveResult result =
            Database.insert(emp, false);

        System.assertEquals(false, result.isSuccess());

        System.assertEquals(
            'Salary cannot be negative.',
            result.getErrors()[0].getMessage()
        );
    }

    // Test 5: Future joining date
    @isTest
    static void testFutureJoiningDate() {

        Employee__c emp = new Employee__c(
            Name = 'Employee Four',
            Joining_Date__c = Date.today().addDays(10)
        );

        Database.SaveResult result =
            Database.insert(emp, false);

        System.assertEquals(false, result.isSuccess());

        System.assertEquals(
            'Joining date cannot be in the future.',
            result.getErrors()[0].getMessage()
        );
    }

    // Test 6: Valid salary update
    @isTest
    static void testValidSalaryUpdate() {

        Employee__c emp = new Employee__c(
            Name = 'Employee Five',
            Salary__c = 30000
        );

        insert emp;

        emp.Salary__c = 60000;
        update emp;

        emp = [
            SELECT Salary__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        System.assertEquals(60000, emp.Salary__c);
    }

    // Test 7: Invalid salary update
    @isTest
    static void testInvalidSalaryUpdate() {

        Employee__c emp = new Employee__c(
            Name = 'Employee Six',
            Salary__c = 30000
        );

        insert emp;

        emp.Salary__c = -1000;

        Database.SaveResult result =
            Database.update(emp, false);

        System.assertEquals(false, result.isSuccess());

        System.assertEquals(
            'Salary cannot be negative.',
            result.getErrors()[0].getMessage()
        );
    }

    // Test 8: Zero salary boundary
    @isTest
    static void testZeroSalary() {

        Employee__c emp = new Employee__c(
            Name = 'Employee Seven',
            Salary__c = 0
        );

        Database.SaveResult result =
            Database.insert(emp, false);

        System.assertEquals(true, result.isSuccess());
    }

    // Test 9: Bulk employee insertion
    @isTest
    static void testBulkEmployeeInsert() {

        List<Employee__c> employees =
            new List<Employee__c>();

        for (Integer i = 0; i < 200; i++) {

            employees.add(new Employee__c(
                Name = 'Employee ' + i,
                Salary__c = 30000
            ));
        }

        Test.startTest();
        insert employees;
        Test.stopTest();

        Set<Id> employeeIds =
            new Map<Id, Employee__c>(employees).keySet();

        List<Employee__c> insertedEmployees = [
            SELECT Department__c, Status__c
            FROM Employee__c
            WHERE Id IN :employeeIds
        ];

        System.assertEquals(
            200, insertedEmployees.size()
        );

        for (Employee__c emp : insertedEmployees) {

            System.assertEquals(
                'IT', emp.Department__c
            );

            System.assertEquals(
                'Active', emp.Status__c
            );
        }
    }
}