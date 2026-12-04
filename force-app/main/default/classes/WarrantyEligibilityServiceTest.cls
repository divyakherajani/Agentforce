@IsTest
private class WarrantyEligibilityServiceTest {

    @TestSetup
    static void createOrders() {
        insert new List<Order_Detail__c>{
            new Order_Detail__c(Name = 'W-RECENT', Status__c = 'Delivered', Delivered_Date__c = Date.today().addDays(-30)),
            new Order_Detail__c(Name = 'W-OLD', Status__c = 'Delivered', Delivered_Date__c = Date.today().addYears(-3)),
            new Order_Detail__c(Name = 'W-ANCIENT', Status__c = 'Delivered', Delivered_Date__c = Date.today().addYears(-6)),
            new Order_Detail__c(Name = 'W-PENDING', Status__c = 'Processing', Expected_Delivery_Date__c = Date.today().addDays(3))
        };
    }

    private static WarrantyEligibilityService.Result check(String orderNumber, String partType) {
        WarrantyEligibilityService.Request req = new WarrantyEligibilityService.Request();
        req.orderNumber = orderNumber;
        req.partType = partType;
        return WarrantyEligibilityService.checkEligibility(new List<WarrantyEligibilityService.Request>{ req })[0];
    }

    @IsTest
    static void recentOrderIsEligible() {
        WarrantyEligibilityService.Result res = check('W-RECENT', null);

        System.assertEquals(true, res.eligible);
        System.assertEquals(Date.today().addDays(-30).addYears(2), res.coverageEndDate);
        System.assert(res.daysRemaining > 0);
        System.assert(res.reason.contains('appliance'));
    }

    @IsTest
    static void applianceCoverExpiresAfterTwoYears() {
        WarrantyEligibilityService.Result res = check('W-OLD', '');

        System.assertEquals(false, res.eligible);
        System.assert(res.daysRemaining < 0);
        System.assert(res.reason.contains('ended'));
    }

    @IsTest
    static void compressorCoveredForFiveYears() {
        WarrantyEligibilityService.Result res = check('#W-OLD ', ' Compressor ');

        System.assertEquals(true, res.eligible);
        System.assertEquals(Date.today().addYears(-3).addYears(5), res.coverageEndDate);
        System.assert(res.reason.contains('compressor'));
    }

    @IsTest
    static void motorCoverExpiresAfterFiveYears() {
        WarrantyEligibilityService.Result res = check('W-ANCIENT', 'motor');

        System.assertEquals(false, res.eligible);
        System.assert(res.reason.contains('motor'));
    }

    @IsTest
    static void undeliveredOrderIsNotEligible() {
        WarrantyEligibilityService.Result res = check('W-PENDING', null);

        System.assertEquals(false, res.eligible);
        System.assertEquals(null, res.coverageEndDate);
        System.assert(res.reason.contains('not been delivered'));
    }

    @IsTest
    static void unknownAndBlankOrderNumbers() {
        System.assert(check('NOPE-999', null).reason.startsWith('No order found'));
        System.assertEquals('Please provide an order number.', check('  ', null).reason);
        System.assertEquals('Please provide an order number.', check('###', null).reason);
    }

    @IsTest
    static void handlesMultipleRequestsInOneCall() {
        List<WarrantyEligibilityService.Request> reqs = new List<WarrantyEligibilityService.Request>();
        for (String num : new List<String>{ 'W-RECENT', 'W-OLD', 'W-PENDING' }) {
            WarrantyEligibilityService.Request req = new WarrantyEligibilityService.Request();
            req.orderNumber = num;
            reqs.add(req);
        }
        reqs.add(null);

        List<WarrantyEligibilityService.Result> results = WarrantyEligibilityService.checkEligibility(reqs);

        System.assertEquals(4, results.size());
        System.assertEquals(true, results[0].eligible);
        System.assertEquals(false, results[1].eligible);
        System.assertEquals(false, results[2].eligible);
        System.assertEquals('Please provide an order number.', results[3].reason);
    }
}
