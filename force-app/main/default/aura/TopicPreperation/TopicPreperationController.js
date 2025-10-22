/**
 * Created by LukasDrescher on 21.02.2019.
 */
({
    doInit: function (component, event, helper) {
        let action = component.get("c.getNamespaceName");
        action.setCallback(this, function (a) {
            let state = a.getState();
            if (state === "SUCCESS") {
                component.set('v.namespaceString', a.getReturnValue());
            }
        });
        $A.enqueueAction(action);

        helper.loadMeetingTopics(component);
        helper.fetchClassificationPicklist(component);
        helper.getTopicCategory(component);
        helper.checkUserEditPermissionHelper(component, event, helper);
        helper.checkInviteButtonVisiable(component)

        window.addEventListener("keydown", function(event) {
            if (event.key === "Escape") {
                helper.closeCreateModal(component);
            }
        }, true);
    },

    loadTopics: function (component, event, helper) {
        let idToDelete = event.getParam("idToDelete");
        let isTempId = idToDelete.indexOf('NewLineTempId') !== -1;
        console.log('isTempId' + isTempId);
        console.log('idToDelete' + idToDelete);

        let MeetingTopicListWithoutCategory = component.get("v.MeetingTopicListWithoutCategory");
        for (var topic in MeetingTopicListWithoutCategory) {
            if (isTempId) {
                if (MeetingTopicListWithoutCategory[topic].NewLineTempId === idToDelete) {
                    MeetingTopicListWithoutCategory.splice(topic, 1);
                }
            } else {
                if (MeetingTopicListWithoutCategory[topic].Id === idToDelete) {
                    MeetingTopicListWithoutCategory.splice(topic, 1);
                }
            }
        }
        component.set('v.MeetingTopicListWithoutCategory', MeetingTopicListWithoutCategory);

        let MeetingTopicListWithCategory = component.get("v.MeetingTopicListWithCategory");
        for (var topic in MeetingTopicListWithCategory) {
            if (isTempId) {
                if (MeetingTopicListWithCategory[topic].NewLineTempId === idToDelete) {
                    MeetingTopicListWithCategory.splice(topic, 1);
                }
            } else {
                if (MeetingTopicListWithCategory[topic].Id === idToDelete) {
                    MeetingTopicListWithCategory.splice(topic, 1);
                }
            }
        }
        component.set('v.MeetingTopicListWithCategory', MeetingTopicListWithCategory);

        let AllTopicList = component.get("v.MeetingTopicList");
        for (var topic in AllTopicList) {
            if (isTempId) {
                if (AllTopicList[topic].NewLineTempId === idToDelete) {
                    AllTopicList.splice(topic, 1);
                }
            } else {
                if (AllTopicList[topic].Id === idToDelete) {
                    AllTopicList.splice(topic, 1);
                }
            }
        }
        component.set('v.MeetingTopicList', AllTopicList);
    },

    addNewTopicLine: function (component, event, helper) {
        helper.addNewTopicLineHelper(component, event);
    },

    saveMeetingTopics: function (component, event, helper) {
        var MeetingTopicList = component.get("v.MeetingTopicList");
        let categories = component.get("v.Categories");
        const action = component.get('c.saveTopicsAndCategories');
        helper.reindexCategoryOrderLocal(component);

        action.setParams({meetingTopicList: MeetingTopicList, categories:categories});

        action.setCallback(this, function (response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                let successLabel = $A.get("$Label.c.Topic_Preparation_Success_Message");
                helper.showToastMessage(component, 'success', 'Success', successLabel);
                helper.loadMeetingTopics(component);
                $A.get("e.c:AddNewRowEvent").fire();
            } else {
                const firstError = errors.length > 0 ? errors[0] : null;
                const errorLabel = (firstError && firstError.message)
                    ? firstError.message
                    : $A.get("$Label.c.Topic_Preparation_Error_Message");
                helper.showToastMessage(component, 'error', 'Error', errorLabel);
            }
        });
        $A.enqueueAction(action);
    },

    openTopicCreation: function (component, event, helper) {
        component.set("v.openCreateModal", true);
        component.set("v.TopicCreation", true);
        component.set("v.CategoryCreation", false);

        let show = JSON.parse(JSON.stringify(component.get('v.Categories'))).length;
        if (show > 0) {
            component.set('v.ifCategoryExist', true);
        }

        helper.generatePriorityNumber(component, event, helper);
    },

    openCategoryCreation: function (component, event, helper) {
        component.set("v.openCreateModal", true);
        component.set("v.CategoryCreation", true);
        component.set("v.TopicCreation", false);
    },

    focusNameField: function (component, event, helper) {
        window.setTimeout(
            $A.getCallback(function () {
                component.find("categoryCreationInput").focus();
            }), 500
        );
    },

    openAgendaCreation: function (component, event, helper) {
        component.set("v.openCreateModal", true);
        component.set("v.AgendaCreation", true);
        component.set("v.CategoryCreation", false);
        component.set("v.TopicCreation", false);
    },

    closeCreateTopicModal: function (component, event, helper) {
        helper.closeCreateModal(component);
    },

    closeAgendaCreation: function (component, event, helper) {
        component.set('v.AgendaCreation', false);
    },

    // Method for Delete Event to delete the Topic from MeetingTopicList
    removeDeletedRow: function (component, event, helper) {
        let index = event.getParam("indexVar");
        var AllTopicList = component.get("v.MeetingTopicList");
        AllTopicList.splice(index, 1);
        // set the MeetingTopicList after remove selected row element
        //component.set("v.MeetingTopicList", AllTopicList);
    },

    saveNewTopic: function (component, event, helper) {
        if (component.get("v.TopicCreation") === true) {
        } else if (component.get("v.CategoryCreation") === true) {
            component.find("newMeetingCategoryForm").submit();
        }
    },

    saveAndCreateNewTopic: function(component, event, helper){
        window.setTimeout(
            $A.getCallback(function () {
                component.set("v.TopicCreation", true);
                component.set("v.openCreateModal", true);
            }), 300
        );
    },

    handleSuccess: function (component, event, helper) {
        helper.loadMeetingTopics(component);
        helper.closeCreateModal(component);
        helper.closeEditModal(component);// close edit test
        helper.getTopicCategory(component);  // update  Categories after category creation
        $A.get("e.c:AddNewRowEvent").fire();
    },

    loadTopicListFromChild: function (component, event, helper) {
        helper.loadMeetingTopics(component);
    },

    handleSubmit: function (component, event, helper) {
        event.preventDefault();
        let fields = event.getParam("fields");
        let namespaceStr = component.get('v.namespaceString');
        if (component.get('v.ifCategoryExist') == true) {
            fields[namespaceStr + 'MeetingTopicCategory__c'] = component.find("category").get("v.value"); // edited
        }
        component.find("newMeetingTopicForm").submit(fields);
        helper.loadMeetingTopics(component);
    },

    preventEnterClick: function(component, event){
        // console.log('preventEnterClick fired');
        event.preventDefault();
    },

    handleCategorySubmit: function (component, event, helper) {
        console.log('submit');
        if (event.getParams().keyCode == 13) {
            event.preventDefault();
            return false;
        }

        event.preventDefault();
        let fields = event.getParam("fields");
        component.find("newMeetingCategoryForm").submit(fields);
    },

    onPipelineChanged: function (component, event, helper) {
        var title = event.getParam('Name');
        var item = event.getParam('Meeting');
        var allLists = component.get('v.MeetingTopicList');
        var actualItem = allLists.find(function (el) {
            return el.id == item.id;
        });
        if (actualItem) {
            actualItem.status = title;
            component.set('v.recordId', actualItem.id);
            component.set('v.MeetingTopicList', allLists);
            console.log('moved to ' + actualItem.id);
        } else {
            console.log('could not find item ', item, ' in list ', allLists);
        }


    },
    allowDrop: function (component, event, helper) {
        event.preventDefault();
        var elem = component.find('dropZone');
        $A.util.addClass(elem, 'slds-drop-zone slds-drop-zone_drag');
    },

    onDrop: function (component, event, helper) {
        helper.onDropHelper(component, event);
    },

    openEditCategory: function (component, event, helper) {
        component.set("v.openEditModal", true);
        helper.getCategoryById(component, event);
    },

    closeEditModal: function (component, event, helper) {
        component.set("v.openEditModal", false);
    },

    handleCategoryEdit: function (component, event, helper) {
        event.preventDefault();
        helper.updateCategory(component, event, helper);
        console.log(event);
    },

    deleteCategoryController: function (component, event, helper) {
        component.set("v.isOpen", true);
        component.set("v.categoryIdToDelete", event.getSource().get("v.value"));
    },

    handleDeleteCategoryEvent: function (component, event, helper) {
        var isOpen = event.getParam("isOpen");
        component.set("v.isOpen", isOpen);
        var categoryIdToDelete = event.getParam("categoryIdToDelete");
        var deleteWithTopics = event.getParam("deleteWithTopics");
        helper.deleteCategoryHelper(component, event, categoryIdToDelete, deleteWithTopics);
    },

    getTransportTopics: function (component, event, helper) {
        helper.getTransportTopicsHelper(component, event);
    },

    refreshTopicPreparation: function (component, event, helper) {
        //event from AgendaTemplate component
        helper.loadMeetingTopics(component);
        helper.fetchClassificationPicklist(component); //
        helper.getTopicCategory(component);
        $A.get('e.force:refreshView').fire();
    },

    selectTemplate: function (component, event, helper) {
        component.set('v.openTemplateSelection', true);
    },

    createTemplate: function (component, event, helper) {
        component.set('v.openTemplateCreation', true);
    },

    closeAgendaTemplateCreation: function (component) {
        component.set('v.openTemplateCreation', false);
    },

    closeAgendaTemplateSelection: function (component) {
        component.set('v.openTemplateSelection', false);
    },

    editTemplate: function (component, event, helper) {
        component.set('v.openTemplateEditing', true);
    },

    checkIsTopicsAvailable: function (component, event, helper) {
        helper.checkIsTopicsAvailableHelper(component, event, helper);
    },

    handleClickInvite: function (component, event, helper) {
        component.set("v.clickedInvite", true);
    },

    keycheck: function (component, event, helper) {
        
        if (event.which == 13) {
            console.log('enter');
            
            event.preventDefault();
            helper.updateCategory(component, event, helper);
           // component.find('newMeetingCategoryEditForm').submit();
            
        }
    },

    onCategoryDragStart: function (component, event, helper) {
        const sourceCategoryId = event.currentTarget.dataset.categoryId;
        event.dataTransfer.dropEffect = 'move';
        event.dataTransfer.setData('text/category-id', sourceCategoryId);
        console.log('[Category DnD] dragstart ->', sourceCategoryId);
    },

    onCategoryDragOver: function (component, event, helper) {
       // event.preventDefault();
    },

    onCategoryDrop: function (component, event, helper) {
       /* event.preventDefault();
        event.stopPropagation();
        const sourceCategoryId = event.dataTransfer.getData('text/category-id');
        const targetCategoryId = event.currentTarget.dataset.categoryId;

        if (!sourceCategoryId || !targetCategoryId || sourceCategoryId === targetCategoryId) {
            return;
        }

        helper.reorderCategoriesLocal(component, sourceCategoryId, targetCategoryId);
        helper.reindexCategoryOrderLocal(component);*/
    }
});