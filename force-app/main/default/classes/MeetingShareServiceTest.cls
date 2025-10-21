@isTest
public with sharing class MeetingShareServiceTest {
    private static final String USER_1_EMAIL = 'testuser1@example.com';
    private static final String USER_2_EMAIL = 'testuser2@example.com';
    private static final String USER_3_EMAIL = 'testuser3@example.com';
    private static final String USER_4_EMAIL = 'testuser4@example.com';
    private static final String MEETING_1_SUBJECT = 'SUBJECT_1';
    private static final String ACCOUNT_1_NAME = 'ACCOUNT_1_TEST_NAME';
    private static final String ACCOUNT_2_NAME = 'ACCOUNT_1_TEST_NAME';
    private static final String MANUAL_ROW_CAUSE = 'Manual';

    @TestSetup
    public static void testSetup() {
        Profile profile = [SELECT Id FROM Profile WHERE (NOT (Name LIKE '%admin%' OR Name LIKE '%read%')) AND UserLicense.Name = 'Salesforce' LIMIT 1];

        User user_1 = new User(
                LastName = 'User1',
                Email = USER_1_EMAIL,
                Username = USER_1_EMAIL + System.currentTimeMillis(),
                Alias = 'user1',
                TimeZoneSidKey = 'Europe/Berlin',
                LocaleSidKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                ProfileId = profile.Id
        );
        User user_2 = new User(
                LastName = 'User2',
                Email = USER_2_EMAIL,
                Username = USER_2_EMAIL + System.currentTimeMillis(),
                Alias = 'user2',
                TimeZoneSidKey = 'Europe/Berlin',
                LocaleSidKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                ProfileId = profile.Id
        );

        User user_3 = new User(
                LastName = 'User3',
                Email = USER_3_EMAIL,
                Username = USER_3_EMAIL + System.currentTimeMillis(),
                Alias = 'user3',
                TimeZoneSidKey = 'Europe/Berlin',
                LocaleSidKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                ProfileId = profile.Id
        );

        User user_4 = new User(
                LastName = 'User4',
                Email = USER_4_EMAIL,
                Username = USER_4_EMAIL + System.currentTimeMillis(),
                Alias = 'user4',
                TimeZoneSidKey = 'Europe/Berlin',
                LocaleSidKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                ProfileId = profile.Id
        );

        insert new List<User>{
                user_1, user_2, user_3, user_4
        };
        // PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'Meeting_Permission'];
        // List<PermissionSetAssignment> permissionSetAssignment = new List<PermissionSetAssignment>{
        //         new PermissionSetAssignment(AssigneeId = user_1.Id, PermissionSetId = ps.Id),
        //         new PermissionSetAssignment(AssigneeId = user_2.Id, PermissionSetId = ps.Id),
        //         new PermissionSetAssignment(AssigneeId = user_3.Id, PermissionSetId = ps.Id),
        //         new PermissionSetAssignment(AssigneeId = user_4.Id, PermissionSetId = ps.Id)
        // };

        // insert permissionSetAssignment;
        Account account_1 = new Account(Name = ACCOUNT_1_NAME, ManufacturerId__c = 'ID0', BillingStreet = 'Teststraße 1', BillingPostalCode = '12345', BillingCity = 'Teststadt', BillingCountry = 'Deutschland');
        Meeting__c meeting_1 = new Meeting__c(
                StartDateTime__c = Datetime.now(),
                EndDateTime__c = Datetime.now().addDays(3),
                Type__c = 'Allgemein',
                Subject__c = MEETING_1_SUBJECT);

        System.runAs(user_4) {
            insert account_1;
            meeting_1.Company__c = account_1.Id;
            insert meeting_1;

            AccountShare user_1_AccountShare = createAccountShare(user_1.Id, account_1.Id);
            AccountShare user_2_AccountShare = createAccountShare(user_2.Id, account_1.Id);

            insert new List<AccountShare>{
                    user_1_AccountShare, user_2_AccountShare
            };
            Attendee__c participant_1 = new Attendee__c(User__c = user_1.Id, Meeting__c = meeting_1.Id);
            Attendee__c participant_3 = new Attendee__c(User__c = user_3.Id, Meeting__c = meeting_1.Id);

            insert new List<Attendee__c>{
                    participant_1, participant_3
            };

            Meeting__Share meetingShareUser1 = new Meeting__Share(
                    ParentId = meeting_1.Id,
                    UserOrGroupId = user_1.Id,
                    AccessLevel = 'Read',
                    RowCause = MANUAL_ROW_CAUSE
            );
            Meeting__Share meetingShareUser2 = new Meeting__Share(
                    ParentId = meeting_1.Id,
                    UserOrGroupId = user_2.Id,
                    AccessLevel = 'Read',
                    RowCause = MANUAL_ROW_CAUSE
            );
            Meeting__Share meetingShareUser3 = new Meeting__Share(
                    ParentId = meeting_1.Id,
                    UserOrGroupId = user_3.Id,
                    AccessLevel = 'Read',
                    RowCause = MANUAL_ROW_CAUSE
            );

            insert new List<Meeting__Share>{
                    meetingShareUser1, meetingShareUser2, meetingShareUser3
            };
        }
    }

    @IsTest
    static void test_removeAccessFromAccountMeetings() {
        //meeting_1 is shared on user_1 user_2 user_3 (type Manual)
        // user_1 and user_2 have manual sharing on meting account
        // user_1 and user_3 are participants
        User user_1 = [SELECT Id, LastName FROM User WHERE Email = :USER_1_EMAIL LIMIT 1];
        User user_2 = [SELECT Id, LastName FROM User WHERE Email = :USER_2_EMAIL LIMIT 1];
        User user_3 = [SELECT Id, LastName FROM User WHERE Email = :USER_3_EMAIL LIMIT 1];
        User user_4 = [SELECT Id, LastName FROM User WHERE Email = :USER_4_EMAIL LIMIT 1];

        //meeting_1 owner is user_4
        Meeting__c meeting = [SELECT Id FROM Meeting__c WHERE Subject__c = :MEETING_1_SUBJECT LIMIT 1];
        meeting.OwnerId = user_4.Id;
        update meeting;

        Set<Id> allUserIds = new Set<Id>{
                user_1.Id, user_2.Id, user_3.Id, user_4.Id
        };
        Map<Id, Meeting__Share> shareByUserId = getShareRecordsByUserId(meeting.Id, allUserIds);

        System.assertEquals(4, shareByUserId.size(), 'Precondition failed: the number of exist shares is not correct');
        // all users except owner
        List<User> usersWithManualShare = new List<User>{
                user_1, user_2, user_3
        };
        for (User user : usersWithManualShare) {
            System.assertEquals('Manual', shareByUserId.get(user.Id)?.RowCause, 'Precondition failed: share type not Manual or share not exist for ' + user.LastName);
        }

        System.assertEquals('Owner', shareByUserId.get(user_4.Id)?.RowCause, 'Precondition failed: share type not Owner or share not exist for ' + user_4.LastName);

        // Deleted AccountShares for user_1 and user_2
        List<AccountShare> sccountShares = [SELECT Id, AccountId, UserOrGroupId FROM AccountShare WHERE UserOrGroupId IN :new List<Id>{user_1.Id, user_2.Id} AND RowCause = 'Manual'];
        delete sccountShares;

        MeetingShareService.removeAccessFromAccountMeetings(sccountShares);

        Map<Id, Meeting__Share> updatedShareByUserId = getShareRecordsByUserId(meeting.Id, allUserIds);

        // meeting owner , user_1 and user_3  have access
        System.assertEquals(3, updatedShareByUserId.size(), 'The number of exist shares is not correct');

        usersWithManualShare = new List<User>{
                user_1, user_3
        };
        for (User user : usersWithManualShare) {
            System.assertEquals('Manual', updatedShareByUserId.get(user.Id)?.RowCause, 'Share type not Manual or share not exist for ' + user.LastName);
        }

        System.assertEquals('Owner', updatedShareByUserId.get(user_4.Id)?.RowCause, 'Share type not Owner or share not exist for ' + user_4.LastName);
    }

    @IsTest
    static void test_removeMeetingIdsWhereUserParticipant() {
         //meeting_1 is shared on user_1 user_2 user_3 (type Manual)
        // user_1 and user_2 have manual sharing on meting account
        // user_1 and user_3 are participants
        User user_1 = [SELECT Id, LastName FROM User WHERE Email = :USER_1_EMAIL LIMIT 1];
        User user_2 = [SELECT Id, LastName FROM User WHERE Email = :USER_2_EMAIL LIMIT 1];
        User user_3 = [SELECT Id, LastName FROM User WHERE Email = :USER_3_EMAIL LIMIT 1];
        User user_4 = [SELECT Id, LastName FROM User WHERE Email = :USER_4_EMAIL LIMIT 1];

        //meeting_1 owner is user_4
        Meeting__c meeting = [SELECT Id FROM Meeting__c WHERE Subject__c = :MEETING_1_SUBJECT LIMIT 1];
        meeting.OwnerId = user_4.Id;
        update meeting;

        Map<Id, Set<Id>> meetingIdsByUserId = new Map<Id, Set<Id>>{
            user_1.id => new Set<Id>{meeting.Id},
            user_2.id => new Set<Id>{meeting.Id},
            user_3.id => new Set<Id>{meeting.Id},
            user_4.id => new Set<Id>{meeting.Id}
        };

        Map<Id, Set<Id>> filteredMeetingIdsByUserId = MeetingShareService.removeMeetingIdsWhereUserParticipant(meetingIdsByUserId);

        // meeting owner , user_1 and user_3  have access
        System.assertEquals(2, filteredMeetingIdsByUserId.size(), 'The number of returned users is not correct');

        List<User> usersWithoutPartisipant = new List<User>{user_2, user_4};
        for (User user : usersWithoutPartisipant) {
            System.assert(filteredMeetingIdsByUserId.keySet().contains(user.Id), 'User ' + user.LastName + ' is not added to filtered map');
        }
    }

    @IsTest
    static void test_grantAccessToAccountMeetings() {
        //meeting_1 is shared on user_1 user_2 user_3 (type Manual)
        // user_1 and user_2 have manual sharing on meting account
        // user_1 and user_3 are participants
        User user_1 = [SELECT Id, LastName FROM User WHERE Email = :USER_1_EMAIL LIMIT 1];
        User user_2 = [SELECT Id, LastName FROM User WHERE Email = :USER_2_EMAIL LIMIT 1];
        User user_3 = [SELECT Id, LastName FROM User WHERE Email = :USER_3_EMAIL LIMIT 1];
        User user_4 = [SELECT Id, LastName FROM User WHERE Email = :USER_4_EMAIL LIMIT 1];

        //meeting_1 owner is user_4
        Meeting__c meeting = [SELECT Id FROM Meeting__c WHERE Subject__c = :MEETING_1_SUBJECT LIMIT 1];
        meeting.OwnerId = user_4.Id;
        update meeting;

        Set<Id> allUserIds = new Set<Id>{user_1.Id, user_2.Id, user_3.Id, user_4.Id};

        List<Meeting__Share> shares = [SELECT Id FROM Meeting__Share WHERE ParentId = :meeting.Id AND RowCause != null];

        delete shares;

        Map<Id, Meeting__Share> updatedShareByUserId = getShareRecordsByUserId(meeting.Id, allUserIds);

        System.assertEquals(1, updatedShareByUserId.size(), 'Precondition failed: the number of exist shares is not correct');
        System.assertEquals('Owner', updatedShareByUserId.get(user_4.Id)?.RowCause, 'Precondition failed: share type not Owner or share not exist for ' + user_4.LastName);

        // Deleted AccountShares for user_1 and user_2
        //TODO
        List<AccountShare> accountShares = [SELECT Id, AccountId, UserOrGroupId FROM AccountShare WHERE AccountId = :meeting.Id AND RowCause = 'Manual'];
        MeetingShareService.grantAccessToAccountMeetings(accountShares);

        updatedShareByUserId = getShareRecordsByUserId(meeting.Id, allUserIds);

        // meeting owner , user_1 and user_3  have access
        System.assertEquals(3, updatedShareByUserId.size(), 'The number of exist shares is not correct');

        List<User> usersWithManualAccountShares = new List<User>{user_1, user_2};
        for (User user : usersWithManualAccountShares) {
            System.assertEquals('Manual', updatedShareByUserId.get(user.Id)?.RowCause, 'Share type not Manual or share not exist for ' + user.LastName);
        }

        System.assertEquals('Owner', updatedShareByUserId.get(user_4.Id)?.RowCause, 'Share type not Owner or share not exist for ' + user_4.LastName);
    }

    

    private static AccountShare createAccountShare(Id userId, Id accountId) {
        AccountShare share = new AccountShare(
                AccountId = accountId,
                UserOrGroupId = userId,
                AccountAccessLevel = 'Edit',
                OpportunityAccessLevel = 'None',
                CaseAccessLevel = 'None',
                RowCause = MANUAL_ROW_CAUSE
        );

        return share;
    }
    
    private static Map<Id, Meeting__Share> getShareRecordsByUserId(Id meetingId, Set<Id> userIds) {
        Map<Id, Meeting__Share> shareByUserId = new Map<Id, Meeting__Share>();

        List<Meeting__Share> shares = [
                SELECT Id, ParentId, UserOrGroupId, RowCause, AccessLevel
                FROM Meeting__Share
                WHERE ParentId = :meetingId AND (RowCause = 'Manual' OR RowCause = 'Owner') AND UserOrGroupId IN :userIds
        ];

        for (Meeting__Share share : shares) {
            shareByUserId.put(share.UserOrGroupId, share);
        }

        return shareByUserId;
    }
}