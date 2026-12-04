/**
 * NovaHome demo only.
 * Invocable warranty check for Flows and the FAQ agent.
 *
 * Rules (sample NovaHome warranty policy, counted from the delivered date):
 *   - Appliance: 2 years
 *   - Compressors and motors: 5 years
 *   - Not eligible until the order has been delivered
 *
 * Runs without sharing like the other order services: the agent user
 * does not own customer orders but must be able to check them.
 */
public without sharing class WarrantyEligibilityService {

    @TestVisible static final Integer STANDARD_YEARS = 2;
    @TestVisible static final Integer MAJOR_PART_YEARS = 5;
    private static final Set<String> MAJOR_PARTS = new Set<String>{ 'compressor', 'motor' };

    public class Request {
        @InvocableVariable(label='Order Number' description='Order number, for example 1002 or #1002.' required=true)
        public String orderNumber;

        @InvocableVariable(label='Part Type' description='Optional part with a fault, for example Compressor or Motor. Leave blank for the whole appliance.')
        public String partType;
    }

    public class Result {
        @InvocableVariable(label='Eligible' description='True if the order is still under warranty.')
        public Boolean eligible;

        @InvocableVariable(label='Coverage End Date' description='Last day of warranty cover. Blank if the order is not found or not delivered.')
        public Date coverageEndDate;

        @InvocableVariable(label='Days Remaining' description='Days of cover left from today. Negative once expired.')
        public Integer daysRemaining;

        @InvocableVariable(label='Reason' description='Plain-English explanation of the result.')
        public String reason;
    }

    @InvocableMethod(label='Check Warranty Eligibility'
        description='Checks whether a NovaHome order is still under warranty: 2 years for the appliance, 5 years for compressors and motors, from the delivered date.')
    public static List<Result> checkEligibility(List<Request> requests) {
        Set<String> orderNumbers = new Set<String>();
        for (Request req : requests) {
            String cleaned = clean(req == null ? null : req.orderNumber);
            if (cleaned != null) {
                orderNumbers.add(cleaned);
            }
        }

        Map<String, Order_Detail__c> ordersByNumber = new Map<String, Order_Detail__c>();
        for (Order_Detail__c o : [
            SELECT Name, Status__c, Delivered_Date__c
            FROM Order_Detail__c
            WHERE Name IN :orderNumbers
        ]) {
            ordersByNumber.put(o.Name, o);
        }

        List<Result> results = new List<Result>();
        for (Request req : requests) {
            results.add(evaluate(req, ordersByNumber));
        }
        return results;
    }

    private static Result evaluate(Request req, Map<String, Order_Detail__c> ordersByNumber) {
        Result res = new Result();
        res.eligible = false;

        String orderNumber = clean(req == null ? null : req.orderNumber);
        if (orderNumber == null) {
            res.reason = 'Please provide an order number.';
            return res;
        }

        Order_Detail__c o = ordersByNumber.get(orderNumber);
        if (o == null) {
            res.reason = 'No order found with number ' + orderNumber + '.';
            return res;
        }

        if (o.Delivered_Date__c == null) {
            res.reason = 'Order ' + o.Name + ' has not been delivered yet, so warranty cover has not started.';
            return res;
        }

        Boolean majorPart = req.partType != null && MAJOR_PARTS.contains(req.partType.trim().toLowerCase());
        Integer years = majorPart ? MAJOR_PART_YEARS : STANDARD_YEARS;
        String coverage = majorPart ? req.partType.trim().toLowerCase() + ' (' + years + '-year cover)' : 'appliance (' + years + '-year cover)';

        res.coverageEndDate = o.Delivered_Date__c.addYears(years);
        res.daysRemaining = Date.today().daysBetween(res.coverageEndDate);
        res.eligible = res.daysRemaining >= 0;
        res.reason = res.eligible
            ? 'Order ' + o.Name + ' is under warranty for the ' + coverage + ' until ' + String.valueOf(res.coverageEndDate) + '.'
            : 'Warranty for the ' + coverage + ' on order ' + o.Name + ' ended on ' + String.valueOf(res.coverageEndDate) + '.';
        return res;
    }

    // Keep only letters, digits and hyphens (e.g. "#1002 " becomes "1002")
    private static String clean(String orderNumber) {
        if (String.isBlank(orderNumber)) {
            return null;
        }
        String cleaned = orderNumber.replaceAll('[^0-9A-Za-z-]', '');
        return String.isBlank(cleaned) ? null : cleaned;
    }
}
