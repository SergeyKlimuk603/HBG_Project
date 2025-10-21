/**
 * Created by LukasDrescher on 21.02.2019.
 */
({
    getMeetingStatus: function (component) {
        var MeetingId = component.get("v.MeetingTopicInstance").Meeting;
        var action = component.get("c.getStatusMeeting");
        action.setParams({MeetingId: MeetingId});
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.MeetingStatus", response.getReturnValue());
            } else {
                console.log("ErrorTest");
            }
        });
        $A.enqueueAction(action);
    },

    fetchClassificationPicklist: function (component) {
        let action = component.get("c.getPicklistvalues");
        action.setParams({
            'objectName': component.get("v.ObjectName"),
            'field_apiname': component.get("v.Classification"),
            'nullRequired': false
        });
        action.setCallback(this, function (a) {
            var state = a.getState();
            if (state === "SUCCESS") {
                component.set("v.ClassificationPicklist", a.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    },

    closeEditTopic: function (component) {
        component.set("v.openEditModal", false);
    },

    handleDragStartStyle: function (component) {
        component.set('v.isClicked', 'true');
    }

})