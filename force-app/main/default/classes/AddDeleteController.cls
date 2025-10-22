/****************************************************************************************************
 * Class AddDeleteController
 *
 *   Create By	    :   LukasDrescher (mindsquare GmbH)
 *   Create Date	:   2019-02-21
 *   Description	:	
 *   Modification Log:
 *   -------------------------------------------------------------------------------------------------
 *   * Developer                        	Date             	Description
 *   * -----------------------------------------------------------------------------------------------                 
 *   * LukasDrescher (mindsquare GmbH)		21.02.2019       	Init version.
 *****************************************************************************************************/

public with sharing class AddDeleteController {
    @AuraEnabled
    public static void saveMeetingTopics(List<MeetingTopic__c> ListMeetingTopics) {
        Insert ListMeetingTopics;
    }

    @AuraEnabled
    public static String getStatusMeeting(Id MeetingId) {
        SecurityHelper.checkAccess(Schema.SObjectType.Meeting__c.Fields.Status__c, false, false);
        Meeting__c meeting = [SELECT Id, Status__c FROM Meeting__c WHERE Id = :MeetingId];
        return meeting.Status__c;
    }

    @AuraEnabled
    public static void deleteMeetingTopic(Id delMeetingTopic) {
        MeetingTopic__c meetingTopicToDelete = new MeetingTopic__c();
        meetingTopicToDelete.Id = delMeetingTopic;
        delete meetingTopicToDelete;
    }

    @AuraEnabled
    public static List<String> getPicklistvalues(String objectName, String field_apiname, Boolean nullRequired) {
        String objectNameWithNamespace = objectName;
        if (objectName.contains('__c')) {
            objectNameWithNamespace = OrgUtils.getNamespacePrefix() + objectName;
        }

        String fieldApiNameWithNamespace = field_apiname;
        if (field_apiname.contains('__c')) {
            fieldApiNameWithNamespace = OrgUtils.getNamespacePrefix() + field_apiname;
        }

        List<String> optionlist = new List<String>();

        Map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();
        Map<String, Schema.SObjectField> field_map = gd.get(objectNameWithNamespace.toLowerCase()).getDescribe().fields.getMap();

        List<Schema.PicklistEntry> picklistValues = field_map.get(fieldApiNameWithNamespace).getDescribe().getPickListValues();

        for (Schema.PicklistEntry pv : picklistValues) {
            optionlist.add(pv.getValue());
        }
        return optionlist;
    }

}