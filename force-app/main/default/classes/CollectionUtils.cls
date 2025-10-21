
public with sharing class CollectionUtils {
    public static Map<Id, Set<Id>> groupByIds(List<SObject> records, String keyField, String valueField
    ) {
        Map<Id, Set<Id>> result = new Map<Id, Set<Id>>();
        if (records == null || records.isEmpty()) {
            return result;
        }

        for (SObject rec : records) {

            Object keyObj = rec.get(keyField);
            Object valObj = rec.get(valueField);

            if (keyObj == null || valObj == null || !(keyObj instanceof Id) || !(valObj instanceof Id)) {
                continue;
            }

            Id key = (Id) keyObj;
            Id val = (Id) valObj;

            if (!result.containsKey(key)) {
                result.put(key, new Set<Id>());
            }
            result.get(key).add(val);
        }
        return result;
    }

    public static Map<Id, Id> mapByIds(List<SObject> records, String keyField, String valueField
    ) {
        Map<Id, Id> result = new Map<Id, Id>();
        if (records == null || records.isEmpty()) {
            return result;
        }

        for (SObject rec : records) {
            Object keyObj = rec.get(keyField);
            Object valObj = rec.get(valueField);

            if (keyObj == null || valObj == null || !(keyObj instanceof Id) || !(valObj instanceof Id)) {
                continue;
            }

            result.put((Id) keyObj, (Id) valObj);
        }

        return result;
    }

    public static Set<Id> mergeIdSets(List<Set<Id>> listOfSets) {
        Set<Id> result = new Set<Id>();
        if (listOfSets == null || listOfSets.isEmpty()) {
            return result;
        }
        for (Set<Id> ids : listOfSets) {
            if (ids != null && !ids.isEmpty()) {
                result.addAll(ids);
            }
        }
        return result;
    }
}