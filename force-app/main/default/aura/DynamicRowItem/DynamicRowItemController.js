/**
 * Created by LukasDrescher on 21.02.2019.
 */
({
    doInit: function (component, event, helper) {
        helper.fetchClassificationPicklist(component);
        helper.getMeetingStatus(component);

    },

    removeTopic: function (component, event, helper) {
        var deleteMeetingTop = component.get("v.MeetingTopicInstance").Id;
        var action = component.get("c.deleteMeetingTopic");
        action.setParams({'delMeetingTopic': deleteMeetingTop});
        action.setCallback(this, function (response) {
            let e = component.getEvent("relatedTopics");

            if (component.get("v.MeetingTopicInstance").Id) {
                e.setParam("idToDelete", component.get("v.MeetingTopicInstance").Id);
            } else {
                e.setParam("idToDelete", component.get("v.MeetingTopicInstance").NewLineTempId);
            }
            e.fire();

        });
        $A.enqueueAction(action);
    },

    handleValueChange: function (component, event, helper) {
        var selectedClass = component.find("InputSelectSingle").get("v.value");
        component.get("v.MeetingTopicInstance").Classification = selectedClass;
    },

    openEditTopic: function (component, event, helper) {
        component.set("v.openEditModal", true);
    },

    closeEditTopicForm: function (component, event, helper) {
        helper.closeEditTopic(component);
    },

    saveUpdateTopic: function (component, event, helper) {
        component.find("updateMeetingTopicForm").submit();
    },

    handleEditSuccess: function (component, event, helper) {
        $A.get("e.c:EditMeetingTopicEvent").fire();
        helper.closeEditTopic(component);
    },

    errorhandle: function (component, event, helper) {
        let errors = event.getParams();
        console.log("response", JSON.stringify(errors));
    },

    isPicked: function (component, event, helper) {
        component.get("v.MeetingTopicInstance").Agenda == true ?
            component.get("v.MeetingTopicInstance").Agenda = false :
            component.get("v.MeetingTopicInstance").Agenda = true;
    },

    onDragStart: function (component, event, helper) {
        helper.handleDragStartStyle(component);
        event.dataTransfer.dropEffect = "move";
        var item = component.get('v.MeetingTopicInstance');
        event.dataTransfer.setData('text', JSON.stringify(item));
    },

    allowDrop: function (component, event, helper) {
        event.preventDefault();
        let elem = component.find('dropZone');
        $A.util.addClass(elem, 'slds-drop-zone slds-drop-zone_drag');
    },

    onTopicDrop: function (component, event, helper) {
        event.preventDefault();
        var targetTopic = component.get('v.MeetingTopicInstance');
        let sourceTopic = JSON.parse(event.dataTransfer.getData('text'));

        if (!(((sourceTopic.Priority_Number + 1) === targetTopic.Priority_Number)
            && targetTopic.MeetingTopicCategory === sourceTopic.MeetingTopicCategory)) {
            let e = component.getEvent("transportTopicsDataEvent");
            e.setParams({
                'sourceTopic': sourceTopic,
                'targetTopic': targetTopic
            });
            e.fire();
        }
    }

})