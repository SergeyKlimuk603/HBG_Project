/****************************************************************************************************
 * Class TopicLoader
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

public with sharing class TopicLoader {

    @AuraEnabled
    public static void updateMeetingTopics(List<MeetingTopic__c> listToUpdate) {
        update listToUpdate;
    }

    @AuraEnabled
    public static void deleteCategory(Id meetingId, Id categoryId, Boolean deleteWithTopics) {

        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.MeetingTopicCategory__c, false, false);

        List<MeetingTopic__c> meetingTopicsList = [
                SELECT Id, Name, MeetingTopicCategory__c
                FROM MeetingTopic__c
                WHERE Meeting__c = :meetingId
                AND MeetingTopicCategory__c = :categoryId
        ];

        if (deleteWithTopics == true) {
            Delete meetingTopicsList;
        } else {
            for (MeetingTopic__c topic : meetingTopicsList) {
                topic.MeetingTopicCategory__c = null;
            }
            Update meetingTopicsList;
        }

        Meeting_Category__c meetingCategory = new Meeting_Category__c();
        meetingCategory.Id = categoryId;
        delete meetingCategory;
    }

    @AuraEnabled
    public static void updateCategory(Meeting_Category__c meetingCategory) {
        update meetingCategory;
    }

    @AuraEnabled
    public static Meeting_Category__c getCategoryById(String categoryId) {
        SecurityHelper.checkAccess(Schema.SObjectType.Meeting_Category__c.Fields.Name, false, false);

        Meeting_Category__c categoryFromDb = [SELECT Id, Name FROM Meeting_Category__c WHERE Id = :categoryId LIMIT 1];
        return categoryFromDb;
    }

    @AuraEnabled
    public static List<MeetingTopicWrapper> getMeetingTopics(Id id) {
        List<MeetingTopic__c> meetingTopicList = new List<MeetingTopic__c>();

        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.Classification__c, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.Goal__c, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.TopicDetails__c, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.Meeting__c, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.Agenda__c, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.MeetingTopicCategory__c, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.Priority_Number__c, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.isAdHoc__c, false, false);

        meetingTopicList = [
                SELECT Id, Name, Classification__c, Goal__c, TopicDetails__c, Meeting__c,
                       Agenda__c, MeetingTopicCategory__c, Priority_Number__c, isAdHoc__c
                FROM MeetingTopic__c
                WHERE Meeting__c = :id AND isAdHoc__c = false
                ORDER BY Priority_Number__c
        ];

        List<MeetingTopicWrapper> mtWrapper = new List<MeetingTopicWrapper>();
        for (MeetingTopic__c mt : meetingTopicList) {
            MeetingTopicWrapper mtw = new MeetingTopicWrapper();
            mtw.Id = mt.Id;
            mtw.Name = mt.Name;
            mtw.Classification = mt.Classification__c;
            mtw.Goal = mt.Goal__c;
            mtw.TopicDetails = mt.TopicDetails__c;
            mtw.Meeting = mt.Meeting__c;
            mtw.Agenda = mt.Agenda__c;
            mtw.MeetingTopicCategory = mt.MeetingTopicCategory__c;
            mtw.Priority_Number = mt.Priority_Number__c;
            mtw.isAdHoc = mt.isAdHoc__c;

            mtWrapper.add(mtw);
        }

        return mtWrapper;
    }

    @AuraEnabled
    public static void saveTopicList(List<MeetingTopicWrapper> meetingTopicList) {
        List<MeetingTopic__c> meetingTopicListDb = new List<MeetingTopic__c>();

        Integer priority = 0;
        for (MeetingTopicWrapper mtw : meetingTopicList) {
            MeetingTopic__c mt = new MeetingTopic__c();
            mt.Id = mtw.Id;
            mt.Name = mtw.Name;
            mt.Classification__c = mtw.Classification;
            mt.Goal__c = mtw.Goal;
            mt.TopicDetails__c = mtw.TopicDetails;
            mt.Meeting__c = mtw.Meeting;
            mt.Agenda__c = mtw.Agenda == null ? false : mtw.Agenda;
            mt.MeetingTopicCategory__c = mtw.MeetingTopicCategory == '' ? null : mtw.MeetingTopicCategory;
            mt.Priority_Number__c = mtw.Priority_Number;
            mt.isAdHoc__c = mtw.isAdHoc == null ? false : mtw.isAdHoc;
            mt.Sort_Number__c = priority;
            
            priority +=1;

            meetingTopicListDb.add(mt);
        }

        for (MeetingTopic__c varMeetingTopic : meetingTopicListDb) {
            if (String.isEmpty(varMeetingTopic.Name)) {
                throw new AuraHandledException(Label.Field_Name_Is_Empty);
            }
        }

        upsert meetingTopicListDb;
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

        if (nullRequired == true) {
            optionlist.add(Label.Unselected_Picklist_Label);
        }

        for (Schema.PicklistEntry pv : picklistValues) {
            optionlist.add(pv.getValue());
        }
        return optionlist;
    }

    @AuraEnabled
    public static void setCategoryOrder(List<Meeting_Category__c> categories) {
        update categories;
    }


    @AuraEnabled
    public static List<MeetingCategoryWrapper> getMeetingCategories(Id idMeeting) {
        SecurityHelper.checkAccess(Schema.SObjectType.Meeting_Category__c.Fields.Meeting__c, false, false);
        List<Meeting_Category__c> mcs = [SELECT Id, Name, Meeting__c FROM Meeting_Category__c where Meeting__c = :idMeeting];

        List<MeetingCategoryWrapper> mcWrapper = new List<MeetingCategoryWrapper>();
        for (Meeting_Category__c mc : mcs) {
            MeetingCategoryWrapper mcw = new MeetingCategoryWrapper();
            mcw.Id = mc.Id;
            mcw.Name = mc.Name;
            mcw.Meeting = mc.Meeting__c;

            mcWrapper.add(mcw);
        }

        return mcWrapper;
    }


    @AuraEnabled
    public static List<Meeting_Category__c> getCategoriesWithTopics(Id idMeeting) {
        SecurityHelper.checkAccess(Schema.SObjectType.Meeting_Category__c.Fields.Meeting__c, false, false);

        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.Name, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.Classification__c, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.Goal__c, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.TopicDetails__c, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.Meeting__c, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.Agenda__c, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.MeetingTopic__c.Fields.MeetingTopicCategory__c, false, false);

        List<Meeting_Category__c> mc = [SELECT Id, Name, Meeting__c, 
                                            (SELECT Id, Name, Classification__c, Goal__c, TopicDetails__c,
                                                    Meeting__c, Agenda__c, MeetingTopicCategory__c
                                             FROM Meeting_Topics__r)
                                        FROM Meeting_Category__c
                                        WHERE Meeting__c = :idMeeting];
        return mc;
    }

    @AuraEnabled
    public static Boolean hasUserTemplateEditingPermission() {

        String userId = UserInfo.getUserId();
        Boolean result = false;

        SecurityHelper.checkAccess(Schema.SObjectType.PermissionSetAssignment.Fields.PermissionSetId, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.PermissionSet.Fields.Name, false, false);
        SecurityHelper.checkAccess(Schema.SObjectType.PermissionSetAssignment.Fields.AssigneeId, false, false);

        List<PermissionSetAssignment> permissionSets = [
                SELECT Id, PermissionSetId, PermissionSet.Name,
                        AssigneeId
                FROM PermissionSetAssignment
                WHERE PermissionSet.Name = 'Meeting_management_template_editing_permission'
        ];

        for (PermissionSetAssignment permissionSetAssignment : permissionSets) {
            if (permissionSetAssignment.AssigneeId == userId) {
                result = true;
            }
        }

        return result;
    }

    @AuraEnabled
    public static String getNamespaceName() {
        return OrgUtils.getNamespacePrefix();
    }

//    @AuraEnabled
//    public static CategoryFieldWrapperClass getCategoryFieldWrapperClass(String id) {
    // id category A051I000003IPH4AAI
    //SELECT Id, Name, Meeting__c FROM Meeting_Category__c WHERE Meeting__c = 'a001i0000045RDCAA2'

    //needed list id of categories

//        List<Meeting_Category__c> categories = new List<Meeting_Category__c>();
//        for (Meeting_Category__c   c : [SELECT Id, Name, Meeting__c FROM Meeting_Category__c WHERE Meeting__c = 'a001i0000045RDCAA2']) {
//
//        }


//        List<TopicMemberWrapperClass> topicMemberWrapperClasses = new List<TopicLoader.TopicMemberWrapperClass>();
//        for (MeetingTopic__c s : [SELECT Id, Name, MeetingTopicCategory__c FROM MeetingTopic__c WHERE MeetingTopicCategory__c = 'a051i000003ipH4AAI']) {
//            TopicMemberWrapperClass tmwc = new TopicMemberWrapperClass();
//            tmwc.id = s.Id;
//            tmwc.Name = s.Name;
//            tmwc.categoryId = s.MeetingTopicCategory__c;
//            topicMemberWrapperClasses.add(tmwc);
//        }
//
//        CategoryFieldWrapperClass cfwc = new CategoryFieldWrapperClass();
//        cfwc.id = 'Cat ID';
//        cfwc.Name = 'Test Category Name';
//        cfwc.topicMemberWrapperClass = topicMemberWrapperClasses;
//
//        return cfwc;

//    }


    @AuraEnabled
    public static void updateTopicCategory(String topicId, String categoryId) {
        MeetingTopic__c meetingTopic = new MeetingTopic__c(Id = topicId, MeetingTopicCategory__c = categoryId);
        update meetingTopic;
    }

    public class CategoryFieldWrapperClass {
        @AuraEnabled public String id;
        @AuraEnabled public String Name;
        @AuraEnabled public List<TopicLoader.TopicMemberWrapperClass> topicMemberWrapperClass;

        public CategoryFieldWrapperClass() {
        }

        public CategoryFieldWrapperClass(String id, String Name, List<TopicLoader.TopicMemberWrapperClass> topicMemberWrapperClass) {
            this.id = id;
            this.Name = Name;
            this.topicMemberWrapperClass = topicMemberWrapperClass;
        }

    }
    
    @AuraEnabled
    public static Boolean getInviteButtonVisiable(){
        try {
            MeetingManagementUserSettings__mdt userSettings = [SELECT Id, ShowInviteButton__c FROM MeetingManagementUserSettings__mdt];
            return userSettings.ShowInviteButton__c;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class TopicMemberWrapperClass {
        @AuraEnabled public String id;
        @AuraEnabled public String Name;
        @AuraEnabled public String categoryId;

        public TopicMemberWrapperClass() {
        }

        public TopicMemberWrapperClass(String id, String Name, String categoryId) {
            this.id = id;
            this.Name = Name;
            this.categoryId = categoryId;
        }
    }

    public class MeetingTopicWrapper {
        @AuraEnabled public String Id { get; set; }
        @AuraEnabled public String Name { get; set; }
        @AuraEnabled public String Classification { get; set; }
        @AuraEnabled public String Goal { get; set; }
        @AuraEnabled public String TopicDetails { get; set; }
        @AuraEnabled public String Meeting { get; set; }
        @AuraEnabled public Boolean Agenda { get; set; }
        @AuraEnabled public String MeetingTopicCategory { get; set; }
        @AuraEnabled public Decimal Priority_Number { get; set; }
        @AuraEnabled public Boolean isAdHoc { get; set; }
    }

    public class MeetingCategoryWrapper {
        @AuraEnabled public String Id { get; set; }
        @AuraEnabled public String Name { get; set; }
        @AuraEnabled public String Meeting { get; set; }
    }

}