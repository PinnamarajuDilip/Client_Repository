@isTest
private class EmployeeServiceTest {

    @isTest
    static void testGetDepartment() {

        Test.startTest();

        String result = EmployeeService.getDepartment();

        Test.stopTest();

        System.assertEquals('IT', result);
    }

    @isTest
    static void testGetSalary() {

        Test.startTest();

        Decimal result = EmployeeService.getSalary();

        Test.stopTest();

        System.assertEquals(50000, result);
    }

    @isTest
    static void testGetEmployeeName() {

        Test.startTest();

        String result = EmployeeService.getEmployeeName();

        Test.stopTest();

        System.assertEquals('Dilip', result);
    }
}