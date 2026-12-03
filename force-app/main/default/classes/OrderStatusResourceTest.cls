@IsTest
private class OrderStatusResourceTest {

    private static Map<String, Object> callEndpoint(String orderNumber) {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/orderstatus';
        req.httpMethod = 'GET';
        if (orderNumber != null) {
            req.addParameter('order', orderNumber);
        }
        RestContext.request = req;
        RestContext.response = new RestResponse();

        OrderStatusResource.getOrder();

        return (Map<String, Object>) JSON.deserializeUntyped(
            RestContext.response.responseBody.toString()
        );
    }

    @IsTest
    static void returnsOrderWhenFound() {
        insert new Order_Detail__c(
            Name = '1002',
            Status__c = 'Processing',
            Product__c = 'Leather Loafers, Size 8',
            Expected_Delivery_Date__c = Date.today().addDays(3)
        );

        Map<String, Object> body = callEndpoint('#1002');

        System.assertEquals(true, body.get('found'));
        System.assertEquals('1002', body.get('order_number'));
        System.assertEquals('Processing', body.get('status'));
        System.assertEquals(200, RestContext.response.statusCode);
    }

    @IsTest
    static void returnsDaysSinceDeliveryForDeliveredOrder() {
        insert new Order_Detail__c(
            Name = '1004',
            Status__c = 'Delivered',
            Product__c = 'Sandals, Size 6',
            Delivered_Date__c = Date.today().addDays(-45)
        );

        Map<String, Object> body = callEndpoint('1004');

        System.assertEquals(true, body.get('found'));
        System.assertEquals('Delivered', body.get('status'));
        System.assertEquals(45, body.get('days_since_delivery'));
        System.assertEquals(String.valueOf(Date.today().addDays(-45)), body.get('delivered_date'));
    }

    @IsTest
    static void returnsNotFoundForUnknownOrder() {
        Map<String, Object> body = callEndpoint('9999');
        System.assertEquals(false, body.get('found'));
    }

    @IsTest
    static void returnsBadRequestWithoutOrderNumber() {
        Map<String, Object> body = callEndpoint(null);
        System.assertEquals(false, body.get('found'));
        System.assertEquals(400, RestContext.response.statusCode);
    }
}