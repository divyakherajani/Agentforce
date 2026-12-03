@IsTest
private class OrderReturnResourceTest {

    private static Map<String, Object> callEndpoint(String orderNumber) {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/orderreturn';
        req.httpMethod = 'POST';
        if (orderNumber != null) {
            req.addParameter('order', orderNumber);
        }
        RestContext.request = req;
        RestContext.response = new RestResponse();

        OrderReturnResource.approveReturn();

        return (Map<String, Object>) JSON.deserializeUntyped(
            RestContext.response.responseBody.toString()
        );
    }

    @IsTest
    static void approvesDeliveredOrder() {
        insert new Order_Detail__c(Name = '1001', Status__c = 'Delivered',
                                   Delivered_Date__c = Date.today().addDays(-6));

        Map<String, Object> body = callEndpoint('1001');

        System.assertEquals(true, body.get('approved'));
        System.assertEquals('Return Approved',
            [SELECT Status__c FROM Order_Detail__c WHERE Name = '1001'].Status__c);
    }

    @IsTest
    static void rejectsOrderNotDelivered() {
        insert new Order_Detail__c(Name = '1002', Status__c = 'Processing');

        Map<String, Object> body = callEndpoint('1002');

        System.assertEquals(false, body.get('approved'));
        System.assertEquals('Processing',
            [SELECT Status__c FROM Order_Detail__c WHERE Name = '1002'].Status__c);
    }

    @IsTest
    static void handlesAlreadyApproved() {
        insert new Order_Detail__c(Name = '1005', Status__c = 'Return Approved');
        Map<String, Object> body = callEndpoint('1005');
        System.assertEquals(true, body.get('approved'));
    }

    @IsTest
    static void handlesUnknownAndMissingOrder() {
        System.assertEquals(false, callEndpoint('9999').get('approved'));
        System.assertEquals(false, callEndpoint(null).get('approved'));
        System.assertEquals(400, RestContext.response.statusCode);
    }
}