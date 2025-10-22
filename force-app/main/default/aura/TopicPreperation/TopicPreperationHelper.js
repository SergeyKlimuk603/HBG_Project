/**
 * Created by LukasDrescher on 21.02.2019.
 */
({
    loadMeetingTopicListWithoutCategory: function (component, meetingTopic) {
        let topicsWithoutCategory = [];
        let meetingTopicList = meetingTopic;
        
        for (var t in meetingTopicList) {
            if (meetingTopicList[t].MeetingTopicCategory == null) {
                topicsWithoutCategory.push(meetingTopicList[t]);
            }
        }
        //sorting
        topicsWithoutCategory.sort((a, b) => (a.Priority_Number > b.Priority_Number) ? 1 : -1);
        component.set('v.MeetingTopicListWithoutCategory', topicsWithoutCategory);
    },

    loadMeetingTopicListWithCategory: function (component, meetingTopic) {
        let topicsWithCategory = [];
        let meetingTopicList = meetingTopic;

        for (var t in meetingTopicList) {
            if (meetingTopicList[t].MeetingTopicCategory != null) {
                topicsWithCategory.push(meetingTopicList[t]);
            }
        }
        //sorting
        topicsWithCategory.sort((a, b) => (a.Priority_Number > b.Priority_Number) ? 1 : -1);
        component.set('v.MeetingTopicListWithCategory', topicsWithCategory);
    },


    loadMeetingTopics: function (component) {
        let action = component.get("c.getMeetingTopics");
        action.setParams({id: component.get("v.recordId")});
        action.setCallback(this, function (response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.MeetingTopicList', response.getReturnValue());
                let meetingTopic = component.get('v.MeetingTopicList');
                // parse MeetingTopicList
                this.loadMeetingTopicListWithoutCategory(component, meetingTopic);
                this.loadMeetingTopicListWithCategory(component, meetingTopic);

            } else {
                console.log(response.getError()[0].message);
            }
        });
        $A.enqueueAction(action);
    },

    checkInviteButtonVisiable: function (component){
        let action = component.get("c.getInviteButtonVisiable");
        action.setCallback(this, function (response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.inviteButtonVisiable', response.getReturnValue());
            } else {
                console.log(response.getError()[0].message);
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

    closeCreateModal: function (component, event) {
        component.set("v.openCreateModal", false);
    },

    closeCategory: function (component, event) {
        component.set("v.openCategoryCreation", false);
    },

    closeEditModal: function (component, event) {
        component.set("v.openEditModal", false);
        this.getTopicCategory(component);// update categories after edit
    },

    getTopicCategory: function (component, event, helper) {
        let action = component.get("c.getMeetingCategories");
        action.setParams({idMeeting: component.get("v.recordId")});
        action.setCallback(this, function (response) {
            var state = response.getState();
            var result = response.getReturnValue();
            component.set("v.Categories", result);
        });
        $A.enqueueAction(action);
    },

    getTopicCategoryWithTopics: function (component, event, helper) {
        let action = component.get("c.getCategoriesWithTopics");
        action.setParams({idMeeting: component.get("v.recordId")});
        action.setCallback(this, function (response) {
            var state = response.getState();
            var result = response.getReturnValue();
            component.set("v.CategoriesWithTopic", result);
        });
        $A.enqueueAction(action);
    },

    getCategoryById: function (component, event) {
        let action = component.get("c.getCategoryById");
        action.setParams({categoryId: event.currentTarget.dataset.categoryId});
        action.setCallback(this, function (response) {
            var state = response.getState();
            var result = response.getReturnValue();
            component.set("v.CategoryToEdit", result);
        });
        $A.enqueueAction(action);
    },

    updateCategory: function (component, event) {
        console.log('test2');
        // let fields = event.getParam("fields");
        
        let meetingCategory = component.get("v.CategoryToEdit");
        //meetingCategory.Name = fields['Name'];
        meetingCategory.Name = component.find("NameInputField").get("v.value");
        meetingCategory.meetingId = component.get("v.recordId");
        console.log('test2');
        console.log(meetingCategory);

        let action = component.get("c.updateCategory");

        action.setParams({'meetingCategory': meetingCategory});
        action.setCallback(this, function (response) {
            var state = response.getState();
            this.closeEditModal(component, event);
        });
        $A.enqueueAction(action);
    },

    deleteCategoryHelper: function (component, event, categoryIdToDelete, deleteWithTopics) {
        let action = component.get("c.deleteCategory");
        action.setParams({
            'meetingId': component.get("v.recordId"),
            'categoryId': categoryIdToDelete,
            'deleteWithTopics': deleteWithTopics
        });
        action.setCallback(this, function (response) {
            this.loadMeetingTopics(component);// update categories after edit
            this.getTopicCategory(component);// update categories after edit

        });
        $A.enqueueAction(action);
    },

    addNewTopicLineHelper: function (component, event) {
        var obj = new Object();
        obj.Name = '';
        obj.Priority_Number = 1;
        obj.Agenda = true;
        obj.Classification = component.get("v.ClassificationPicklist[0]");
        obj.MeetingTopicCategory = '';
        obj.Goal = '';
        obj.TopicDetails = '';
        obj.Meeting = component.get("v.recordId");
        obj.NewLineTempId = 'NewLineTempId' + Date.now();

        var meetingTopicListWithoutCategory = component.get("v.MeetingTopicListWithoutCategory");
        meetingTopicListWithoutCategory.push(obj);
        component.set("v.MeetingTopicListWithoutCategory", meetingTopicListWithoutCategory);

        var meetingTopicList = component.get("v.MeetingTopicList");
        meetingTopicList.push(obj);
        component.set("v.MeetingTopicList", meetingTopicList);
    },

    getTransportTopicsHelper: function (component, event) {
        let sourceTopic = JSON.parse(JSON.stringify(event.getParam('sourceTopic')));
        let targetTopic = JSON.parse(JSON.stringify(event.getParam('targetTopic')));
        this.changeOrderOfMeetingTopicListWithoutCategory(component, event, sourceTopic, targetTopic);
    },

    changeOrderOfMeetingTopicListWithoutCategory: function (component, event, sourceTopic, targetTopic) {
        let meetingTopicList = component.get('v.MeetingTopicList');
        let meetingTopicListSorted = this.topicsToSort(sourceTopic, targetTopic, meetingTopicList);
        component.set('v.meetingTopicListSorted', meetingTopicListSorted);
        this.listMeetingTopicsToUpdate(component, event, meetingTopicListSorted);
        this.loadMeetingTopicListWithoutCategory(component, meetingTopicListSorted);
        this.loadMeetingTopicListWithCategory(component, meetingTopicListSorted);
    },

    topicsToSort: function (sourceTopic, targetTopic, meetingTopics) {
        for (let topic in meetingTopics) {
            if (meetingTopics[topic].Id == sourceTopic.Id) {
                meetingTopics[topic].MeetingTopicCategory = targetTopic.MeetingTopicCategory;
            }
            if (sourceTopic.Priority_Number < targetTopic.Priority_Number) {
                if (meetingTopics[topic].Priority_Number == sourceTopic.Priority_Number) {
                    meetingTopics[topic].Priority_Number = (targetTopic.Priority_Number - 1);
                } else if (meetingTopics[topic].Priority_Number > sourceTopic.Priority_Number
                    && meetingTopics[topic].Priority_Number < targetTopic.Priority_Number) {
                    meetingTopics[topic].Priority_Number = (meetingTopics[topic].Priority_Number - 1);
                }
                // if source number > target number
            } else if (sourceTopic.Priority_Number > targetTopic.Priority_Number) {
                if (meetingTopics[topic].Priority_Number >= targetTopic.Priority_Number
                    && meetingTopics[topic].Priority_Number < sourceTopic.Priority_Number) {
                    meetingTopics[topic].Priority_Number = meetingTopics[topic].Priority_Number + 1;
                } else if (meetingTopics[topic].Priority_Number == sourceTopic.Priority_Number) {
                    meetingTopics[topic].Priority_Number = targetTopic.Priority_Number;
                }
            }
        }
        meetingTopics.sort((a, b) => (a.Priority_Number > b.Priority_Number) ? 1 : -1);
        return meetingTopics;
    },

    listMeetingTopicsToUpdate: function (component, event, sortedObj) {
        let action = component.get("c.updateMeetingTopics");
        action.setParams({
            'listToUpdate': sortedObj
        });
        action.setCallback(this, function (a) {
            var state = a.getState();
            if (state === "SUCCESS") {
                console.log(' TopicsWithCategories Update SUCCESS');
            } else if (state === "ERROR") {
                console.log('error ' + state.error[0].message());
            }
        });
        $A.enqueueAction(action);
    },


    generatePriorityNumber: function (component) {
        let max = 0;
        let topicList = component.get("v.MeetingTopicList");

        for (let t of topicList) {
            if (t.Priority_Number > max) {
                max = t.Priority_Number;
            }
        }
        ++max;
        component.set('v.generatedNumber', max);
    },

    showToastMessage: function (component, messageType, messageTitle, messageText) {
        let toastEvent = $A.get('e.force:showToast');
        toastEvent.setParams({
            'type': messageType,
            'title': messageTitle,
            'message': messageText,
        });
        toastEvent.fire();
    },


    onDropHelper: function (component, event) {

        event.preventDefault();
        var elem = component.find('dropZone');
        $A.util.removeClass(elem, 'zone');

        let categoryId = event.currentTarget.dataset.categoryId;
        let topic = JSON.parse(event.dataTransfer.getData('text'));

        var allTopics = component.get('v.MeetingTopicList');

        var actualTopic = allTopics.find(function (el) {
            return el.Id == topic.Id;
        });

        let maxPriorityNumber = 0;

        for (let t in allTopics) {
            if (allTopics[t].Priority_Number > maxPriorityNumber) {
                maxPriorityNumber = allTopics[t].Priority_Number;
            }
        }

        for (let t in allTopics) {
            if (allTopics[t].Id == actualTopic.Id) {
                allTopics[t].MeetingTopicCategory = categoryId;
                if (categoryId == undefined) {
                    allTopics[t].MeetingTopicCategory = null;
                }
                allTopics[t].Priority_Number = maxPriorityNumber + 1;
            }
        }

        this.loadMeetingTopicListWithoutCategory(component, allTopics);
        this.loadMeetingTopicListWithCategory(component, allTopics);

        $A.get('e.force:refreshView').fire();
        this.listMeetingTopicsToUpdate(component, event, allTopics);

    },

    checkUserEditPermissionHelper: function (component, event, helper) {
        let action = component.get("c.hasUserTemplateEditingPermission");
        action.setCallback(this, function (response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                //set true or false result to the hasUserEditPermission attribute
                component.set('v.hasUserEditPermission', response.getReturnValue())
            } else {
                console.log(response.getError()[0].message);
            }
        });
        $A.enqueueAction(action);
    },

    checkIsTopicsAvailableHelper: function (component, event, helper) {

        let MeetingTopicListWithoutCategory = component.get('v.MeetingTopicListWithoutCategory');
        let MeetingTopicListWithCategory = component.get('v.MeetingTopicListWithCategory');
        // No topic is created yet
        if(MeetingTopicListWithoutCategory.length === 0 && MeetingTopicListWithCategory.length === 0){
            component.set('v.displayAlert', true);
            component.set('v.alertMessage', 'Noch keine Themen angelegt');
        }else {
            component.set('v.displayAlert', false);
        }
    },


    reorderCategoriesLocal: function (component, sourceId, targetId) {

        let categories = JSON.parse(JSON.stringify(component.get('v.Categories') || []));
        if (!categories.length) return;

        const fromIdx = categories.findIndex(c => c.Id === sourceId);
        const toIdx   = categories.findIndex(c => c.Id === targetId);
        if (fromIdx === -1 || toIdx === -1 || fromIdx === toIdx) return;

        const [moved] = categories.splice(fromIdx, 1);
        categories.splice(toIdx, 0, moved);

        component.set('v.Categories', categories);
    },

    reindexCategoryOrderLocal: function (component) {

        let categories = JSON.parse(JSON.stringify(component.get('v.Categories') || []));
        console.log('BEFORE REINDEX:'+JSON.stringify(component.get('v.Categories')));
        categories.forEach((c, idx) => { c.Order__c = idx; });
        component.set('v.Categories', categories);
        console.log('after REINDEX:'+JSON.stringify(component.get('v.Categories')));
    }


})