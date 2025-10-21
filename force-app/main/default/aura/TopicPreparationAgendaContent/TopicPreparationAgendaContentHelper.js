/**
 * Created by ab on 2019-08-12.
 */
({

    closeCreateAgendaCreationModalHelper: function (component, event) {
        let e = component.getEvent("topicPreparationCloseAgendaCreation");
        e.fire();
        component.set('v.isAgendaSelected', false);
        component.set('v.isGenerateSelected', false);
    },

    getTopicsWithoutCategory: function (meetingTopicList, categories, isTopicSelected, isClassificationSelected, isGoalSelected, isTopicDetailsSelected) {
        let topicsWithoutCategory = '';

        // topics without categories 
        for (let meetingTopicListElement of meetingTopicList) {
            if (meetingTopicListElement.Agenda) {
                if (meetingTopicListElement.MeetingTopicCategory == undefined) {
                    topicsWithoutCategory += '<ul>';
                    if (isTopicSelected) {
                        console.log($A.get("$Label.c.Topic_Name"))
                        topicsWithoutCategory += '<li><b>' + $A.get("$Label.c.Topic_Name") + ' </b> ' + meetingTopicListElement.Name;
                    }

                    topicsWithoutCategory += '<ul>';

                    if (isClassificationSelected) {
                        console.log($A.get("$Label.c.Topic_Classification"))
                        topicsWithoutCategory += '<li><b>' + $A.get("$Label.c.Topic_Classification") + ' </b> ' + meetingTopicListElement.Classification + '</li>';
                    }
                    if (meetingTopicListElement.Goal) {
                        topicsWithoutCategory += '<li><b>' + $A.get("$Label.c.Topic_Goal") + ' </b> ' + meetingTopicListElement.Goal + '</li>';
                    }
                    if (isTopicDetailsSelected) {
                        if (meetingTopicListElement.TopicDetails == undefined) {
                        } else {
                            topicsWithoutCategory += '<li><b>' + $A.get("$Label.c.Topic_Details_For_Email") + ' </b> ' + meetingTopicListElement.TopicDetails + '</li>';
                        }
                    }

                    topicsWithoutCategory += '</ul>';
                    topicsWithoutCategory += '</li>';
                    topicsWithoutCategory += '</ul>';
                }
            }
        }

        topicsWithoutCategory = topicsWithoutCategory === '' ? '' : ('<p><b>' + $A.get("$Label.c.Topic_Without_Category") + '</b></p>' + topicsWithoutCategory);

        return topicsWithoutCategory;
    },

    getTopicsWithCategory: function (topicsWithoutCategory, meetingTopicList, categories, isTopicSelected, isClassificationSelected, isGoalSelected, isTopicDetailsSelected) {
        let categoriesWithTopicsToInterface = '';


        // check if topic without categories not empty
        topicsWithoutCategory !== '' ? categoriesWithTopicsToInterface += topicsWithoutCategory : null;

        categories.forEach((category) => {
            category.numberOfTopics = 0
            meetingTopicList.forEach((topic) => {
                if (topic.Agenda && topic.MeetingTopicCategory === category.Id) {
                    category.numberOfTopics += 1
                }
            })
        })

        //topic with categories
        for (let category of categories) {
            if (category.numberOfTopics)
                categoriesWithTopicsToInterface += '<p><b>' + category.Name + '</b></p>';
            for (let meetingTopicListElement of meetingTopicList) {
                if (meetingTopicListElement.Agenda) {
                    if (meetingTopicListElement.MeetingTopicCategory === category.Id) {
                        categoriesWithTopicsToInterface += '<ul>';

                        if (isTopicSelected) {
                            categoriesWithTopicsToInterface += '<li><b>' + $A.get("$Label.c.Topic_For_Email") + ' </b> ' + meetingTopicListElement.Name;
                        }

                        categoriesWithTopicsToInterface += '<ul>';

                        if (isClassificationSelected) {
                            categoriesWithTopicsToInterface += '<li><b>' + $A.get("$Label.c.Classification_For_Email") + ' </b> ' + meetingTopicListElement.Classification + '</li>';
                        }
                        if (meetingTopicListElement.Goal) {
                            if (meetingTopicListElement.Goal !== undefined) {
                                categoriesWithTopicsToInterface += '<li><b>' + $A.get("$Label.c.Goal_For_Email") + ' </b> ' + meetingTopicListElement.Goal + '</li>';
                            }
                        }
                        if (isTopicDetailsSelected) {
                            if (meetingTopicListElement.TopicDetails === undefined) {
                            } else {
                                categoriesWithTopicsToInterface += '<li><b>' + $A.get("$Label.c.Details_For_Email") + ' </b> ' + meetingTopicListElement.TopicDetails + '</li>';
                            }
                        }

                        categoriesWithTopicsToInterface += '</ul>';
                        categoriesWithTopicsToInterface += '</li>';
                        categoriesWithTopicsToInterface += '</ul>';
                    }
                }
            }
        }
        return categoriesWithTopicsToInterface;
    },

    generateSpacesHelper: function(spacesLength){
        let spaces = '';
        for (let i = 0; i < spacesLength; i++) {
            spaces +=  ' &#173 ';
        }
        return spaces;
    },



    topicPreparationAgendaContentHelper: function (component, event) {

        let meetingTopicList = component.get('v.MeetingTopicList');
        let categories = component.get('v.Categories');


        let isTopicSelected = component.get('v.Topic');
        let isClassificationSelected = component.get('v.Classification');
        let isGoalSelected = component.get('v.Goal');
        let isTopicDetailsSelected = component.get('v.TopicDetails');


        let topicsWithoutCategory = this.getTopicsWithoutCategory(meetingTopicList, categories, isTopicSelected, isClassificationSelected, isGoalSelected, isTopicDetailsSelected);

        let categoriesWithTopicsToInterface = this.getTopicsWithCategory(topicsWithoutCategory, meetingTopicList, categories, isTopicSelected, isClassificationSelected, isGoalSelected, isTopicDetailsSelected);

        component.set('v.agendaFieldValue', categoriesWithTopicsToInterface);


    },

    saveAgendaHelper: function (component, event) {
        let action = component.get("c.saveAgenda");
        let editor = component.find("editor");
        action.setParams({
            meetingId: component.get("v.recordId"),
            agenda: editor.get("v.value")
        });
        action.setCallback(this, function (response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.dataForPDF', editor.get("v.value"));
                this.openGenerateWindowHelper(component);
            } else {
                console.log(response.getError()[0].message);
            }
        });
        $A.enqueueAction(action);
    },

    openGenerateWindowHelper: function (component) {
        $A.get('e.force:refreshView').fire();
        component.set('v.isAgendaSelected', false);
        component.set('v.isGenerateSelected', true);
    },

    openEditorHelper: function (component) {
        !component.get('v.isAgendaSelected') ? component.set('v.isAgendaSelected', true) : component.set('v.isAgendaSelected', false);
        component.get('v.isGenerateSelected') ? component.set('v.isGenerateSelected', false) : component.set('v.isGenerateSelected', true);
    },

    getAgendaFieldHelper: function (component, event) {
        let action = component.get("c.getAgenda");

        action.setParams({
            meetingId: component.get("v.recordId")
        });
        action.setCallback(this, function (response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.agendaFieldValue', response.getReturnValue());
                $A.get('e.force:refreshView').fire();
                this.isAgendaExist(component, response.getReturnValue());
            } else {
                console.log(response.getError()[0].message);
            }
        });
        $A.enqueueAction(action);
    },

    isAgendaExist: function (component, returnedValue) {
        if (returnedValue == '' || returnedValue == null) {
            this.topicPreparationAgendaContentHelper(component);
        }
    },

    generatePDFHelper: function (component, event) {
        let editorData = component.get('v.dataForPDF');
        let url = 'https://meetingmanagement-dev-ed--c.visualforce.com/apex/printPDF?editorData=';
        let headerData = component.get('v.headerData');
        let footerData = component.get('v.footerData');
		url += '&meetingId=';
        url += component.get("v.recordId");
        url += '&pdfTemplateId=';
        url += component.get("v.pdfTemplateId");

        let urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": url});
        urlEvent.fire();
    },

    getMergedEmailHtmlBodyHelper: function (component) {
        let action = component.get("c.getMergedEmailHtmlBody");
        action.setCallback(this, function (response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                let result = response.getReturnValue();

                let agendaFieldValue = '<div id="htmlValue">';
                agendaFieldValue += component.get('v.agendaFieldValue');
                result = result.replace('<div id="htmlValue">', agendaFieldValue);
                component.set('v.testString', result);
            } else {
                console.log(response.getError()[0].message);
            }
        });
        $A.enqueueAction(action);
    },

    getEmailTemplatesHelper: function (component, event) {
        let action = component.get("c.getEmailTemplates");
        action.setCallback(this, function (response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                let result = response.getReturnValue();
                component.set('v.emailTemplates', result);
            } else {
                console.log(response.getError()[0].message);
            }
        });
        $A.enqueueAction(action);
    },

    getPDFTemplatesHelper: function (component) {
        let action = component.get("c.getPdfTemplates");
        action.setCallback(this, function (response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                let result = response.getReturnValue();
                component.set('v.pdfTemplates', result);
            } else {
                console.log(response.getError()[0].message);
            }
        });
        $A.enqueueAction(action);
    },

    selectHeaderAndFooterValueHelper: function (component) {
        let template = component.find("pdfTemplate").get("v.value");
        let listPDF = component.get('v.pdfTemplates');
        for (let i = 0; i < listPDF.length; i++) {
            if(listPDF[i].Id == template){
                component.set('v.headerData', listPDF[i].Header__c);
                component.set('v.footerData', listPDF[i].Footer__c);
                component.set('v.pdfTemplateId', listPDF[i].Id);
            }
        }
    },

})