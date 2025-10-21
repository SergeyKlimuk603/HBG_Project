({
    openModel: function (component, event, helper) {
        // for Display Model,set the "isOpen" attribute to "true"
        component.set("v.isOpen", true);
    },

    closeModel: function (component, event, helper) {
        // for Hide/Close Model,set the "isOpen" attribute to "Fasle"

        var deleteEvent = component.getEvent("deleteEvent");

        deleteEvent.setParams({"isOpen": false});

        deleteEvent.fire();
        //component.set("v.isOpen", false);
    },

    deleteAll: function (component, event, helper) {
        // Display alert message on the click on the "Like and Close" button from Model Footer
        // and set set the "isOpen" attribute to "False for close the model Box.
        var categoryIdToDelete = component.get("v.categoryIdToDelete");

        var deleteEvent = component.getEvent("deleteEvent");

        deleteEvent.setParams({
            "isOpen": false,
            "categoryIdToDelete": categoryIdToDelete,
            "deleteWithTopics": true
        });

        deleteEvent.fire();
    },
    deleteOnlyCategory: function (component, event, helper) {
        // Display alert message on the click on the "Like and Close" button from Model Footer 
        // and set set the "isOpen" attribute to "False for close the model Box.
        var categoryIdToDelete = component.get("v.categoryIdToDelete");

        var deleteEvent = component.getEvent("deleteEvent");

        deleteEvent.setParams({
            "isOpen": false,
            "categoryIdToDelete": categoryIdToDelete,
            "deleteWithTopics": false
        });

        deleteEvent.fire();
    },
})