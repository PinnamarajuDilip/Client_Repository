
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

        // Validate negative salary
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

        // Validate maximum salary
        if (emp.Salary__c != null &&
            emp.Salary__c > 1000000) {

            emp.Salary__c.addError(
                'Salary cannot exceed 1000000.'
            );
        }

        // Assign Management department
        if (emp.Salary__c != null &&
            emp.Salary__c >= 100000) {

            emp.Department__c = 'Management';
        }

    } // End of for loop

} // End of trigger
