trigger EmployeeTrigger on Employee__c (
    before insert, before update
) {
    for (Employee__c emp : Trigger.new) {

        // Assign default department
        if (String.isBlank(emp.Department__c)) {
            emp.Department__c = 'IT';
        }

        // Assign default status
        if (String.isBlank(emp.Status__c)) {
            emp.Status__c = 'Active';
        }

        // Validate salary
        if (emp.Salary__c != null &&
            emp.Salary__c < 0) {

            emp.Salary__c.addError(
                'Salary cannot be negative.'
            );
        }

        // Validate joining date
        if (emp.Joining_Date__c != null &&
            emp.Joining_Date__c > Date.today()) {

            emp.Joining_Date__c.addError(
                'Joining date cannot be in the future.'
            );
        }
    }
}