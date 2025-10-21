/**
 * Created by ab on 2019-08-12.
 */
({

    doInit: function (component, event, helper) {
        helper.getAgendaFieldHelper(component, event);
        helper.getPDFTemplatesHelper(component);

        window.setTimeout(
            $A.getCallback(function() {
                helper.topicPreparationAgendaContentHelper(component, event);
            }), 600
       );
    },

    closeCreateAgendaCreationModal: function (component, event, helper) {
        helper.closeCreateAgendaCreationModalHelper(component, event);
        // document.body.style.overflow = 'visible';
    },

    getValue: function (component, event, helper) {
        let editor = component.find("editor");
    },

    handleTopic: function (component, event, helper) {
        let isTopicSelected = component.get('v.Topic');
        isTopicSelected ? component.set('v.Topic', false) : component.set('v.Topic', true);
        helper.topicPreparationAgendaContentHelper(component, event);
    },
    handleClassification: function (component, event, helper) {
        let isClassificationSelected = component.get('v.Classification');
        isClassificationSelected ? component.set('v.Classification', false) : component.set('v.Classification', true);
        helper.topicPreparationAgendaContentHelper(component, event);
    },

    handleGoal: function (component, event, helper) {
        let isGoalSelected = component.get('v.Goal');
        isGoalSelected ? component.set('v.Goal', false) : component.set('v.Goal', true);
        helper.topicPreparationAgendaContentHelper(component, event);
    },

    handleDetails: function (component, event, helper) {
        let isTopicDetailsSelected = component.get('v.TopicDetails');
        isTopicDetailsSelected ? component.set('v.TopicDetails', false) : component.set('v.TopicDetails', true);
        helper.topicPreparationAgendaContentHelper(component, event);
    },

    openGenerateWindow: function (component, event, helper) {

        helper.selectHeaderAndFooterValueHelper(component);

        //save data when generate button was clicked
        helper.saveAgendaHelper(component, event);
    },

    openEditor: function (component, event, helper) {
        helper.openEditorHelper(component);
    },

    generatePDF: function (component, event, helper) {
        helper.generatePDFHelper(component, event);
    },



})