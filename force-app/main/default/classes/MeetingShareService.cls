/****************************************************************************************************
* Class MeetingShareService
*
*   Create By   :  Andrei Pivavarchyk (mindsquare GmbH)
*   Create Date :  10.09.2025
*   Description :  MeetingShareService contains logic to share meetings based on different conditions
*
*   Modification Log:
*   -------------------------------------------------------------------------------------------------
*   * Developer                             Date           Description
*   * -----------------------------------------------------------------------------------------------
*   * Andrei Pivavarchyk (mindsquare GmbH)  10.09.2025     Init version.
****************************************************************************************************/

public without sharing class MeetingShareService {

    public static void removeAccessFromAccountMeetings(List<AccountShare> accountShareRecords) {
        if (accountShareRecords == null || accountShareRecords.isEmpty()) return;

        Map<Id, Set<Id>> meetingIdsByUserId = getMeetingIdsByUserIdBasedOnAccountShares(accountShareRecords);
        Map<Id, Set<Id>> filteredMeetingIdsByUserId = removeMeetingIdsWhereUserParticipant(meetingIdsByUserId);

        removeMeetingAccess(filteredMeetingIdsByUserId);
    }

    public static Map<Id, Set<Id>> removeMeetingIdsWhereUserParticipant(Map<Id, Set<Id>> meetingIdsByUserId) {
        Map<Id, Set<Id>> filteredMeetingIdsByUserId = new Map<Id, Set<Id>>();
        if (meetingIdsByUserId == null || meetingIdsByUserId.isEmpty()) {
            return filteredMeetingIdsByUserId;
        }

        Map<Id, Set<Id>> participantMeetingIdsByUserId = new Map<Id, Set<Id>>();
        participantMeetingIdsByUserId = getParticipantMeetingIdsByUserId (meetingIdsByUserId);
        System.debug('-----participantMeetingIdsByUserId: ' + participantMeetingIdsByUserId);

        for (Id userId : meetingIdsByUserId.keySet()) {
            Set<Id> meetingIds = meetingIdsByUserId.get(userId);
            Set<Id> meetingIdsWhereUserParticipant = participantMeetingIdsByUserId.get(userId);
            if (filteredMeetingIdsByUserId.get(userId) == null) {
                filteredMeetingIdsByUserId.put(userId, new Set<Id>());
            }
            for (Id meetingToCheckId : meetingIds) {
                if (meetingIdsWhereUserParticipant == null || !meetingIdsWhereUserParticipant.contains(meetingToCheckId)) {
                    filteredMeetingIdsByUserId.get(userId).add(meetingToCheckId);
                }
            }
        }
        return filteredMeetingIdsByUserId;
    }

    public static void grantAccessToAccountMeetings(List<AccountShare> accountShareRecords) {
        if (accountShareRecords == null || accountShareRecords.isEmpty()) return;

        Map<Id, Set<Id>> meetingIdsByUserId = getMeetingIdsByUserIdBasedOnAccountShares(accountShareRecords);
        grantMeetingAccess(meetingIdsByUserId);
    }

    public static Map<Id, Set<Id>> getMeetingIdsByUserIdBasedOnAccountShares(List<AccountShare> accountShareRecords) {
        Map<Id, Set<Id>> meetingIdsByUserId = new Map<Id, Set<Id>>();
        Map<Id, Set<Id>> userIdsByAccountId = new Map<Id, Set<Id>>();
        Map<Id, Set<Id>> meetingIdsByAccountIds = new Map<Id, Set<Id>>();

        if (accountShareRecords == null || accountShareRecords.isEmpty()) return meetingIdsByUserId;

        for (AccountShare share : accountShareRecords) {
            if (!userIdsByAccountId.containsKey(share.AccountId)) {
                userIdsByAccountId.put(share.AccountId, new Set<Id>());
            }
            userIdsByAccountId.get(share.AccountId).add(share.UserOrGroupId);
        }

        meetingIdsByAccountIds = getMeetingIdsByAccountIds(userIdsByAccountId.keySet());

        for (Id accountId : userIdsByAccountId.keySet()) {
            Set<Id> userIds = userIdsByAccountId.get(accountId);

            Set<Id> accountMeetings = meetingIdsByAccountIds.get(accountId);
            if (accountMeetings == null || accountMeetings.isEmpty()) {
                continue;
            }

            for (Id userId : userIds) {
                if(meetingIdsByUserId.get(userId)==null){
                    meetingIdsByUserId.put(userId, new Set<Id>());
                }
                meetingIdsByUserId.get(userId).addAll(accountMeetings);
            }
        }
        return meetingIdsByUserId;
    }

    public static Map<Id, Set<Id>> getMeetingIdsByAccountIds(Set<Id> accountIds) {
        Map<Id, Set<Id>> meetingIdsByAccountIds = new Map<Id, Set<Id>>();
        if (accountIds == null || accountIds.isEmpty()) return meetingIdsByAccountIds;

        List<Meeting__c> meetings = [
                SELECT Id, Company__c
                FROM Meeting__c
                WHERE Company__c IN :accountIds
        ];

        meetingIdsByAccountIds = CollectionUtils.groupByIds(meetings,Meeting__c.Company__c.toString(), Meeting__c.Id.toString());

        return meetingIdsByAccountIds;
    }

    public static void grantMeetingAccess(Map<Id, Set<Id>> meetingIdsByUserId) {
        if (meetingIdsByUserId == null || meetingIdsByUserId.isEmpty()) return;
        List<Meeting__Share> shareRecordsToInsert = new List<Meeting__Share>();

        Map<Id, List<Meeting__Share>> existingMeetingShareRecordsByUserId = getExistingMeetingShareRecordsByUserId(
                meetingIdsByUserId,
                new List<String>{
                        'Manual', 'Owner'
                }
        );

        for (Id userId : meetingIdsByUserId.keySet()) {
            Set<Id> userMeetingsIdsToShare = meetingIdsByUserId.get(userId);
            Set<Id> alreadySharedMeetingIds = new Set<Id>();
            if (userMeetingsIdsToShare == null) continue;

            List<Meeting__Share> existingShareRecords = existingMeetingShareRecordsByUserId.get(userId);

            if(existingShareRecords!=null){
                for (Meeting__Share shareRecord : existingShareRecords) {
                    alreadySharedMeetingIds.add(shareRecord.ParentId);
                }
            }


            for (Id meetingId : userMeetingsIdsToShare) {

                if (alreadySharedMeetingIds.contains(meetingId)) {
                    continue;
                }
                shareRecordsToInsert.add(createMeetingShare(userId, meetingId));
            }
        }

        insert shareRecordsToInsert;
    }
    public static void grantMeetingShare(List<Attendee__c> participantList) {
        if (participantList == null) return;

        Map<Id, Set<Id>> meetingIdsByUserId = new Map<Id, Set<Id>>();

        for (Attendee__c participant : participantList) {
            Id userId = participant.User__c;

            if (userId != null) {
                if (!meetingIdsByUserId.containsKey(userId)) {
                    meetingIdsByUserId.put(userId, new Set<Id>());
                }
                meetingIdsByUserId.get(userId).add(participant.Meeting__c);
            }
        }
        grantMeetingAccess(meetingIdsByUserId);
    }

    public static void removeMeetingAccess(Map<Id, Set<Id>> meetingIdsByUserId) {
        if (meetingIdsByUserId == null || meetingIdsByUserId.isEmpty()) return;

        Map<Id, List<Meeting__Share>> existingMeetingShareRecordsByUserId = getExistingMeetingShareRecordsByUserId(
                meetingIdsByUserId,
                new List<String>{
                        'Manual'
                }
        );

        List<Meeting__Share> allShareRecordIdsToDelete = new List<Meeting__Share>();

        for (Id userId : existingMeetingShareRecordsByUserId.keySet()) {

            allShareRecordIdsToDelete.addAll(existingMeetingShareRecordsByUserId.get(userId));
        }
        delete allShareRecordIdsToDelete;
    }

    public static Map<Id, Set<Id>> getParticipantMeetingIdsByUserId(Map<Id, Set<Id>> meetingIdsByUserId) {
        Map<Id, Set<Id>> participantMeetingIdsByUserId = new Map<Id, Set<Id>>();
        if (meetingIdsByUserId == null || meetingIdsByUserId.isEmpty()) {
            return participantMeetingIdsByUserId;
        }
        Set<Id> allMeetings = new Set<Id>();

        for (Id userId : meetingIdsByUserId.keySet()) {
            allMeetings.addAll(meetingIdsByUserId.get(userId));
        }

        List<Attendee__c> meetingParticipants = [
                SELECT Id, Meeting__c, User__c
                FROM Attendee__c
                WHERE User__c IN :meetingIdsByUserId.keySet()
                AND Meeting__c IN :allMeetings
        ];

        for (Attendee__c meetingParticipant : meetingParticipants) {
            Id meetingId = meetingParticipant.Meeting__c;
            Id userId = meetingParticipant.User__c;
            if (!participantMeetingIdsByUserId.containsKey(userId)) {
                participantMeetingIdsByUserId.put(userId, new Set<Id>());
            }
            participantMeetingIdsByUserId.get(userId).add(meetingId);
        }

        return participantMeetingIdsByUserId;
    }

    public static void removeMeetingShare(List<Attendee__c> participants) {
        if(participants == null || participants.isEmpty()) return;

        Set<Id> allMeetingIds = new Set<Id>();
        Map<Id, Set<Id>> userIdToMeetingIdsToProcess = new Map<Id, Set<Id>>();
        Set<Id> participantUserIds = new Set<Id>();

        userIdToMeetingIdsToProcess = CollectionUtils.groupByIds(participants, Attendee__c.User__c.toString(), Attendee__c.Meeting__c.toString());
        participantUserIds = userIdToMeetingIdsToProcess.keySet();
        allMeetingIds = CollectionUtils.mergeIdSets(userIdToMeetingIdsToProcess.values());

        List<Meeting__c> meetings = [SELECT Id, Company__c FROM Meeting__c WHERE Id IN :allMeetingIds];
        Map<Id, Id> meetingIdToAccountId = CollectionUtils.mapByIds(meetings, Meeting__c.Id.toString(), Meeting__c.Company__c.toString());
        List<String> sharingRowCauses = new List<String>{
                'Manual'
        };

        List<AccountShare> accountShares = [
                SELECT Id, AccountId, UserOrGroupId, RowCause
                FROM AccountShare
                WHERE AccountId IN :meetingIdToAccountId.values()
                AND UserOrGroupId IN :participantUserIds
                AND RowCause IN :sharingRowCauses
        ];

        Map<Id, Set<Id>> sharedAccountIdToUserIds = CollectionUtils.groupByIds(accountShares, AccountShare.AccountId.toString(), AccountShare.UserOrGroupId.toString());
        Map<Id, Set<Id>> userIdToMeetingIdsToRemoveAccess = new Map<Id, Set<Id>>();

        for (Id userIdToProcess : userIdToMeetingIdsToProcess.keySet()) {
            if (userIdToMeetingIdsToRemoveAccess.get(userIdToProcess) == null) {
                userIdToMeetingIdsToRemoveAccess.put(userIdToProcess, new Set<Id>());
            }

            Set<Id> meetingsToProcessIds = userIdToMeetingIdsToProcess.get(userIdToProcess);

            for (Id meetingIdToProcess : meetingsToProcessIds) {
                Id accountId = meetingIdToAccountId.get(meetingIdToProcess);
                Set<Id> userIds = sharedAccountIdToUserIds.get(accountId);

                if (userIds != null && !userIds.contains(userIdToProcess)) {
                    continue;
                }
                userIdToMeetingIdsToRemoveAccess.get(userIdToProcess).add(meetingIdToProcess);
            }
        }
        Map<Id, Set<Id>> filteredMeetingIdsByUserId = removeMeetingIdsWhereUserParticipant(userIdToMeetingIdsToRemoveAccess);
        removeMeetingAccess(filteredMeetingIdsByUserId);
    }

    public static Map<Id, List<Meeting__Share>> getExistingMeetingShareRecordsByUserId(
            Map<Id, Set<Id>> meetingIdsByUserId,
            List<String> sharingRowCauses) {

        Map<Id, List<Meeting__Share>> sharedMeetingsByUserId = new Map<Id, List<Meeting__Share>>();
        Set<Id> allMeetingIds = new Set<Id>();

        if (meetingIdsByUserId == null || meetingIdsByUserId.isEmpty() || sharingRowCauses == null || sharingRowCauses.isEmpty()) {
            return sharedMeetingsByUserId;
        }

        for (Id userId : meetingIdsByUserId.keySet()) {
            allMeetingIds.addAll(meetingIdsByUserId.get(userId));
        }

        List<Meeting__Share> existingShareRecords = [
                SELECT Id, ParentId, UserOrGroupId, RowCause
                FROM Meeting__Share
                WHERE RowCause IN :sharingRowCauses
                AND UserOrGroupId IN :meetingIdsByUserId.keySet()
                AND ParentId IN :allMeetingIds
        ];

        for (Meeting__Share meetingShare : existingShareRecords) {
            Id userId = meetingShare.UserOrGroupId;
            Id meetingId = meetingShare.ParentId;
            Set<Id> userMeetings = meetingIdsByUserId.get(userId);

            if (!sharedMeetingsByUserId.containsKey(userId)) {
                sharedMeetingsByUserId.put(userId, new List<Meeting__Share>());
            }
            if (userMeetings.contains(meetingId)) {
                sharedMeetingsByUserId.get(userId).add(meetingShare);
            }
        }

        return sharedMeetingsByUserId;
    }

    public static Meeting__Share createMeetingShare(Id userId, Id meetingId) {
        Meeting__Share share = new Meeting__Share();
        share.ParentId = meetingId;
        share.UserOrGroupId = userId;
        share.AccessLevel = 'Read';
        share.RowCause = 'Manual';
        return share;
    }
}