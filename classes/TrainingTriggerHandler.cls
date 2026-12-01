
public with sharing class TrainingTriggerHandler {

    public static void afterInsert(List<Training__c> listNew) {

        Map<Id, String> mapContactIds = new Map<Id, String>();

        for (Training__c item : listNew) {
            if (item.Contact__c != null) {
                mapContactIds.put(item.Contact__c, item.Status__c);
            }
        }

        List<Contact> listContact = [
            SELECT Id, Training_Status__c
            FROM Contact
            WHERE Id IN :mapContactIds.keySet()
        ];

        for (Contact item : listContact) {
            if (mapContactIds.containsKey(item.Id)) {
                item.Training_Status__c = mapContactIds.get(item.Id);
            }
        }

        if (!listContact.isEmpty()) {
            update listContact;
        }
    }


    public static void afterUpdate(
        List<Training__c> listNew,
        Map<Id, Training__c> mapOld
    ) {

        Map<Id, String> mapContactIds = new Map<Id, String>();

        for (Training__c item : listNew) {

            Training__c oldRecord = mapOld.get(item.Id);

            if (item.Status__c != oldRecord.Status__c &&
                item.Contact__c != null) {

                mapContactIds.put(item.Contact__c, item.Status__c);
            }
        }

        if (mapContactIds.isEmpty()) {
            return;
        }

        List<Contact> listContact = [
            SELECT Id, Training_Status__c,
                (SELECT Id, Course_Name__c, Status__c
                 FROM Trainings__r)
            FROM Contact
            WHERE Id IN :mapContactIds.keySet()
        ];

        List<Contact> listContactUpdate = new List<Contact>();

        for (Contact ct : listContact) {

            if (ct.Trainings__r != null && !ct.Trainings__r.isEmpty()) {

                Boolean isCompleted = true;

                for (Training__c tn : ct.Trainings__r) {

                    if (tn.Status__c != 'Completed') {
                        isCompleted = false;
                        break;
                    }
                }

                if (isCompleted == true) {
                    ct.Training_Status__c = 'Completed';
                }
                else {
                    ct.Training_Status__c = mapContactIds.get(ct.Id);
                }

                listContactUpdate.add(ct);
            }
        }

        if (!listContactUpdate.isEmpty()) {
            update listContactUpdate;
        }
    }
}

