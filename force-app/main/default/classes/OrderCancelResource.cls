/**
 * ShopEasy demo only.
 * Public REST endpoint that cancels ONE order that has not shipped yet,
 * so the Intercom Fin data connector can complete a cancellation.
 *
 * Rule (from the "How to Cancel an Order" article):
 * an order can be cancelled only while its status is Processing.
 *
 * URL (through the Salesforce Site):
 *   POST https://<your-site-domain>/services/apexrest/ordercancel?order=1002
 *
 * Updates only Order_Detail__c.Status__c (Processing -> Cancelled).
 */
@RestResource(urlMapping='/ordercancel/*')
global without sharing class OrderCancelResource {

    @HttpPost
    global static void cancelOrder() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');

        String orderNumber = req.params.get('order');
        if (String.isBlank(orderNumber)) {
            respond(res, 400, false, null, null, 'Please provide an order number.');
            return;
        }
        orderNumber = orderNumber.replaceAll('[^0-9A-Za-z-]', '');

        List<Order_Detail__c> orders = [
            SELECT Id, Name, Status__c
            FROM Order_Detail__c
            WHERE Name = :orderNumber
            LIMIT 1
        ];

        if (orders.isEmpty()) {
            respond(res, 200, false, orderNumber, null, 'No order found with this number.');
            return;
        }

        Order_Detail__c o = orders[0];

        if (o.Status__c == 'Cancelled') {
            respond(res, 200, true, o.Name, o.Status__c, 'This order was already cancelled.');
            return;
        }
        if (o.Status__c == 'Shipped') {
            respond(res, 200, false, o.Name, o.Status__c,
                'This order has already shipped, so it cannot be cancelled. It can be returned after delivery.');
            return;
        }
        if (o.Status__c == 'Delivered' || o.Status__c == 'Return Approved') {
            respond(res, 200, false, o.Name, o.Status__c,
                'This order has already been delivered, so it cannot be cancelled. A return can be requested instead.');
            return;
        }
        if (o.Status__c != 'Processing') {
            respond(res, 200, false, o.Name, o.Status__c,
                'This order cannot be cancelled in its current status.');
            return;
        }

        o.Status__c = 'Cancelled';
        update o;

        respond(res, 200, true, o.Name, o.Status__c,
            'Order cancelled. Any payment will be refunded to the original payment method.');
    }

    private static void respond(RestResponse res, Integer code, Boolean cancelled,
                                String orderNumber, String status, String message) {
        res.statusCode = code;
        res.responseBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{
            'cancelled' => cancelled,
            'order_number' => orderNumber,
            'status' => status,
            'message' => message
        }));
    }
}