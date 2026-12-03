/**
 * ShopEasy demo only.
 * Public REST endpoint that approves a return for ONE delivered order,
 * so the Intercom Fin data connector can complete a return.
 *
 * The return-window rule (e.g. 30 days) is NOT checked here on purpose:
 * it lives in the Fin Procedure, so it can be changed live in the demo.
 * This endpoint only checks that the order exists and is Delivered.
 *
 * URL (through the Salesforce Site):
 *   POST https://<your-site-domain>/services/apexrest/orderreturn?order=1001
 *
 * Check the object and field API names below match your org.
 */
@RestResource(urlMapping='/orderreturn/*')
global without sharing class OrderReturnResource {

    @HttpPost
    global static void approveReturn() {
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

        if (o.Status__c == 'Return Approved') {
            respond(res, 200, true, o.Name, o.Status__c, 'The return for this order was already approved.');
            return;
        }

        if (o.Status__c != 'Delivered') {
            respond(res, 200, false, o.Name, o.Status__c,
                'This order has not been delivered yet, so it cannot be returned.');
            return;
        }

        o.Status__c = 'Return Approved';
        update o;

        respond(res, 200, true, o.Name, o.Status__c,
            'Return approved. The refund will be processed in 5-7 working days after we receive the item.');
    }

    private static void respond(RestResponse res, Integer code, Boolean approved,
                                String orderNumber, String status, String message) {
        res.statusCode = code;
        res.responseBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{
            'approved' => approved,
            'order_number' => orderNumber,
            'status' => status,
            'message' => message
        }));
    }
}