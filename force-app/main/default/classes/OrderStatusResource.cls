/**
 * ShopEasy demo only.
 * Public REST endpoint that returns the status of ONE order by order number,
 * so the Intercom Fin data connector can answer "Where is my order 1002?".
 *
 * URL (through a Salesforce Site):
 *   https://<your-site-domain>/services/apexrest/orderstatus?order=1002
 *
 * Returns no customer personal data (no name, email or amount).
 * Check the object and field API names below match your org.
 */
@RestResource(urlMapping='/orderstatus/*')
global without sharing class OrderStatusResource {

    @HttpGet
    global static void getOrder() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');

        String orderNumber = req.params.get('order');
        if (String.isBlank(orderNumber)) {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{
                'found' => false,
                'message' => 'Please provide an order number.'
            }));
            return;
        }

        // Keep only letters, digits and hyphens (e.g. "#1002 " becomes "1002")
        orderNumber = orderNumber.replaceAll('[^0-9A-Za-z-]', '');

        List<Order_Detail__c> orders = [
            SELECT Name, Status__c, Product__c,
                   Expected_Delivery_Date__c, Delivered_Date__c
            FROM Order_Detail__c
            WHERE Name = :orderNumber
            LIMIT 1
        ];

        if (orders.isEmpty()) {
            res.statusCode = 200;
            res.responseBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{
                'found' => false,
                'order_number' => orderNumber,
                'message' => 'No order found with this number.'
            }));
            return;
        }

        Order_Detail__c o = orders[0];
        res.statusCode = 200;
        res.responseBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{
            'found' => true,
            'order_number' => o.Name,
            'status' => o.Status__c,
            'product' => o.Product__c,
            'expected_delivery_date' => o.Expected_Delivery_Date__c == null ? null : String.valueOf(o.Expected_Delivery_Date__c),
            'delivered_date' => o.Delivered_Date__c == null ? null : String.valueOf(o.Delivered_Date__c),
            // Number of days since delivery, so Fin can apply the return rule (e.g. 30 days)
            'days_since_delivery' => o.Delivered_Date__c == null ? null : o.Delivered_Date__c.daysBetween(Date.today())
        }));
    }
}