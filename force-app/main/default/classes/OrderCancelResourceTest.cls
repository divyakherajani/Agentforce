@IsTest
private class OrderCancelResourceTest {

    private static Map<String, Object> callEndpoint(String orderNumber) {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/ordercancel';
        req.httpMethod = 'POST';
        if (orderNumber != null) {
            req.addParameter('order', orderNumber);
        }
        RestContext.request = req;
        RestContext.response = new RestResponse();

        OrderCancelResource.cancelOrder();

        return (Map<String, Object>) JSON.deserializeUntyped(
            RestContext.response.responseBody.toString()
        );
    }

    private static String statusOf(String orderNumber) {
        return [SELECT Status__c FROM Order_Detail__c WHERE Name = :orderNumber].Status__c;
    }

    @IsTest
    static void cancelsProcessingOrder() {
        insert new Order_Detail__c(Name = '1002', Status__c = 'Processing');
        System.assertEquals(true, callEndpoint('1002').get('cancelled'));
        System.assertEquals('Cancelled', statusOf('1002'));
    }

    @IsTest
    static void doesNotCancelShippedOrder() {
        insert new Order_Detail__c(Name = '1006', Status__c = 'Shipped');
        System.assertEquals(false, callEndpoint('1006').get('cancelled'));
        System.assertEquals('Shipped', statusOf('1006'));
    }

    @IsTest
    static void doesNotCancelDeliveredOrder() {
        insert new Order_Detail__c(Name = '1001', Status__c = 'Delivered');
        System.assertEquals(false, callEndpoint('1001').get('cancelled'));
        System.assertEquals('Delivered', statusOf('1001'));
    }

    @IsTest
    static void handlesAlreadyCancelledUnknownAndMissing() {
        insert new Order_Detail__c(Name = '1004', Status__c = 'Cancelled');
        System.assertEquals(true, callEndpoint('1004').get('cancelled'));
        System.assertEquals(false, callEndpoint('9999').get('cancelled'));
        System.assertEquals(false, callEndpoint(null).get('cancelled'));
        System.assertEquals(400, RestContext.response.statusCode);
    }
}