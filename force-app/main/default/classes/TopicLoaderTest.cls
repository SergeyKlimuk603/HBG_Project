/**
 * Created by ab on 2019-09-18.
 */

@IsTest
public with sharing class TopicLoaderTest {


    @TestSetup
    private static void testSetup() {

        TestFactory.generateUserAndInsert();
//        User user = TestFactory.getInsertedUser();

//        System.runAs(user) {
        Meeting__c meeting = new Meeting__c(StartDateTime__c = System.today().addDays(10), EndDateTime__c = System.today().addDays(11),
                Type__c = 'Allgemein', Subject__c = 'Get-together with Bertha', Status__c = 'Draft');
        insert meeting;


        Meeting_Category__c meetingCategory = new Meeting_Category__c(Name = 'meetingCategory', Meeting__c = meeting.Id);
        insert meetingCategory;

        List<MeetingTopic__c> meetingTopics = new List<MeetingTopic__c>();
        for (Integer i = 0; i < 10; i++) {
            MeetingTopic__c meetingTopic = new MeetingTopic__c(Name = 'Name' + i, Meeting__c = meeting.Id,
                    Classification__c = 'Upsell', MeetingTopicCategory__c = [SELECT Id FROM Meeting_Category__c].Id);
            meetingTopics.add(meetingTopic);
        }
        insert meetingTopics;
//        }
    }

    @IsTest
    public static void updateMeetingTopics_Test() {
        List<MeetingTopic__c> meetingTopics = [SELECT Id, Name, Classification__c FROM MeetingTopic__c LIMIT 10];

        for (MeetingTopic__c meetingTopic : meetingTopics) {
            meetingTopic.Name = 'test';
        }

        TopicLoader.updateMeetingTopics(meetingTopics);

        for (MeetingTopic__c meetingTopic : meetingTopics) {
            System.assertEquals('test', meetingTopic.Name);
        }

    }

    @IsTest
    public static void updateCategory_Test() {
        String oldName;
        String newName;

        Meeting_Category__c categoryBefore = [SELECT Id, Name FROM Meeting_Category__c WHERE Name = 'meetingCategory'];
        oldName = categoryBefore.Name;
        //set new name
        categoryBefore.Name = 'new Name';
        //update category
        TopicLoader.updateCategory(categoryBefore);
        //select changes
        Meeting_Category__c categoryAfter = [SELECT Id, Name FROM Meeting_Category__c WHERE Name = 'new Name'];
        newName = categoryAfter.Name;

        System.assertNotEquals(oldName, newName);
    }

    @IsTest
    public static void getCategoryById() {
        String categoryId = [SELECT Id, Name FROM Meeting_Category__c].Id;
        Meeting_Category__c fromDb = TopicLoader.getCategoryById(categoryId);
        System.assertEquals('meetingCategory', fromDb.Name);
    }


    @IsTest
    public static void updateTopicCategory_Test() {
        Meeting_Category__c newCategory = new Meeting_Category__c(Name = 'new Category', Meeting__c = TestFactory.getMeetingId());
        insert newCategory;
        //new category
        Meeting_Category__c newCategoryFromDb = [SELECT Id, Name FROM Meeting_Category__c WHERE Name = 'new Category' LIMIT 1];

        MeetingTopic__c meetingTopicBeforeUpdate = [SELECT Id, Name, MeetingTopicCategory__c FROM MeetingTopic__c LIMIT 1];

        TopicLoader.updateTopicCategory(meetingTopicBeforeUpdate.Id, newCategory.Id);

        MeetingTopic__c meetingTopicAfterUpdate = [SELECT Id, Name, MeetingTopicCategory__c FROM MeetingTopic__c WHERE MeetingTopicCategory__c = :newCategoryFromDb.Id];

        System.assertEquals(newCategoryFromDb.Id, meetingTopicAfterUpdate.MeetingTopicCategory__c);
    }


    @IsTest
    public static void TopicMemberWrapperClass_Constructor() {
        TopicLoader.TopicMemberWrapperClass memberWrapperClass = new TopicLoader.TopicMemberWrapperClass();
        System.assertEquals(null, memberWrapperClass.Name);
    }

    @IsTest
    public static void TopicMemberWrapperClass_ConstructorWithParams() {
        String id = 'testId';
        String Name = 'testName';
        String categoryId = 'categoryId';
        TopicLoader.TopicMemberWrapperClass memberWrapperClass = new TopicLoader.TopicMemberWrapperClass(Id, Name, categoryId);

        System.assertEquals('testName', memberWrapperClass.Name);
    }


    @IsTest
    public static void getMeetingTopics_Test() {
        String meetingId = [SELECT Id FROM Meeting__c].Id;
        List<TopicLoader.MeetingTopicWrapper> meetingTopicsFromDb = TopicLoader.getMeetingTopics(meetingId);
        System.assertEquals(10, meetingTopicsFromDb.size());
    }


    @IsTest
    public static void saveTopicList_NegativeWithEmptyName() {
        List<MeetingTopic__c> emptyNames = [SELECT Id, Name FROM MeetingTopic__c];
        for (MeetingTopic__c meetingTopic : emptyNames) {
            meetingTopic.Name = '';
        }

        List<TopicLoader.MeetingTopicWrapper> mtws = new List<TopicLoader.MeetingTopicWrapper>();
        for (MeetingTopic__c mt : emptyNames) {
            TopicLoader.MeetingTopicWrapper mtw = new TopicLoader.MeetingTopicWrapper();
            mtw.Id = mt.Id;
            mtw.Name = '';

            mtws.add(mtw);
        }
        
        List<Boolean> b = new List<Boolean>();
        try {
            TopicLoader.saveTopicList(mtws);
        } catch (Exception e) {
            if (e.getMessage().equalsIgnoreCase('Script-thrown exception')) {
                b.add(true);
            }
        }

        for (Boolean bool : b) {
            System.assertEquals(true, bool);
        }

    }

    @IsTest
    public static void saveTopicList_Positive() {
        MeetingTopic__c meetingTopic = [SELECT Id, Name, Goal__c FROM MeetingTopic__c LIMIT 1];
        meetingTopic.Goal__c = 'Added goal';

        List<MeetingTopic__c> meetingTopics = new List<MeetingTopic__c>();
        meetingTopics.add(meetingTopic);

        List<TopicLoader.MeetingTopicWrapper> mtws = new List<TopicLoader.MeetingTopicWrapper>();
        TopicLoader.MeetingTopicWrapper mtw = new TopicLoader.MeetingTopicWrapper();
        mtw.Id = meetingTopic.Id;
        mtw.Name = meetingTopic.Name;
        mtw.Goal = meetingTopic.Goal__c;
        mtw.Classification = 'Upsell';

        mtws.add(mtw);

        TopicLoader.saveTopicList(mtws);
        MeetingTopic__c result = [SELECT Id, Name, Goal__c FROM MeetingTopic__c WHERE Id = :meetingTopic.Id];
        System.assertEquals('Added goal', result.Goal__c);
    }

    @IsTest
    public static void CategoryFieldWrapperClass_TestConstructor() {
        TopicLoader.CategoryFieldWrapperClass categoryFieldWrapperClass = new TopicLoader.CategoryFieldWrapperClass();
        System.assertEquals(null, categoryFieldWrapperClass.Name);
    }


    @IsTest
    public static void CategoryFieldWrapperClass_TestConstructorWithArgs() {
        String id = 'testId';
        String Name = 'testName';
        List<TopicLoader.TopicMemberWrapperClass> classes = new List<TopicLoader.TopicMemberWrapperClass>();

        TopicLoader.CategoryFieldWrapperClass categoryFieldWrapperClass = new TopicLoader.CategoryFieldWrapperClass(id, Name, classes);
        System.assertEquals('testId', categoryFieldWrapperClass.id);
    }


//    @IsTest
//    public static void getCategoryFieldWrapperClass_Test(){
//        String id = 'a051i000003ipH4AAI';
//
//        TopicLoader.CategoryFieldWrapperClass  categoryFieldWrapperClass = TopicLoader.getCategoryFieldWrapperClass(id);
//        System.assertEquals('Cat ID', categoryFieldWrapperClass.id);
//    }

    @IsTest
    public static void getCategoriesWithTopics_Test() {
        String meetingId = [SELECT Id FROM Meeting__c LIMIT 1].Id;
        List<Meeting_Category__c> meetingCategories = TopicLoader.getCategoriesWithTopics(meetingId);
        System.assertEquals('meetingCategory', meetingCategories[0].Name);
    }

    @IsTest
    public static void getMeetingCategories_Test() {
        String meetingId = [SELECT Id FROM Meeting__c LIMIT 1].Id;
        List<TopicLoader.MeetingCategoryWrapper> meetingCategories = TopicLoader.getMeetingCategories(meetingId);
        System.assertEquals('meetingCategory', meetingCategories[0].Name);
    }

    @IsTest
    public static void deleteCategory_TestDeleteWithTopics_Negative() {
        String meetingId = [SELECT Id FROM Meeting__c LIMIT 1].Id;
        String categoryId = [SELECT Id FROM Meeting_Category__c LIMIT 1].Id;
        Boolean deleteWithTopics = false;

        TopicLoader.deleteCategory(meetingId, categoryId, deleteWithTopics);

        List<MeetingTopic__c> meetingTopicsListAfter = [
                SELECT Id, Name, MeetingTopicCategory__c
                FROM MeetingTopic__c
                WHERE Meeting__c = :meetingId
        ];

        for (MeetingTopic__c meetingTopic : meetingTopicsListAfter) {
            System.assertEquals(null, meetingTopic.MeetingTopicCategory__c);
        }

    }

    @IsTest
    public static void deleteCategory_TestDeleteWithTopics_Positive() {
        String meetingId = [SELECT Id FROM Meeting__c LIMIT 1].Id;
        String categoryId = [SELECT Id FROM Meeting_Category__c LIMIT 1].Id;
        Boolean deleteWithTopics = true;

        TopicLoader.deleteCategory(meetingId, categoryId, deleteWithTopics);

        List<MeetingTopic__c> meetingTopicsListAfter = [
                SELECT Id, Name, MeetingTopicCategory__c
                FROM MeetingTopic__c
                WHERE Meeting__c = :meetingId
        ];

        System.assertEquals(0, meetingTopicsListAfter.size());
    }

    @IsTest
    public static void hasUserTemplateEditingPermission_Test() {

        User user = TestFactory.getInsertedUser();

        // Query your permission set name from Organization that your want to test.
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'Meeting_management_template_editing_permission'];
//
        // Assign the above inserted user for the above Permission Set.
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = user.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;

//         Run your code with inserted user.
        System.runAs(user) {
            Boolean result = TopicLoader.hasUserTemplateEditingPermission();
            //check if user has permission
            System.assert(result);
        }

    }


}