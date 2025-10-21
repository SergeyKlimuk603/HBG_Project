({
    handleDragStart : function(component, event, helper) {
        var index = event.target.getAttribute('data-index');
        component.set("v.dragIndex", parseInt(index, 10));
        console.log('-----dragIndex: ', component.get("v.dragIndex"));
    },

    allowDrop : function(component, event, helper) {
        event.preventDefault();
    },

    handleDrop : function(component, event, helper) {
        event.preventDefault();
        var dragIndex = component.get("v.dragIndex");
        var dropTarget = event.target;

        console.log('-----dragIndex_1: ', dragIndex);
        console.log('-----dropTarget_1: ', dropTarget);

        // ищем ближайший элемент с data-index
        while (dropTarget && !dropTarget.getAttribute('data-index')) {
            dropTarget = dropTarget.parentNode;
        }

        if (!dropTarget) return;

        var dropIndex = parseInt(dropTarget.getAttribute('data-index'), 10);
        if (dragIndex === dropIndex) return;

        var images = component.get("v.images");
        var dragged = images.splice(dragIndex, 1)[0];
        images.splice(dropIndex, 0, dragged);
        component.set("v.images", images);
    }
})