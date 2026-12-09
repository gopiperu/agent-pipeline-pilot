@IsTest
private class PilotInvoiceCalculatorTest {
    @IsTest
    static void lineTotalMultipliesQtyByPrice() {
        Assert.areEqual(25, PilotInvoiceCalculator.lineTotal(5, 5));
    }

    @IsTest
    static void lineTotalHandlesDecimals() {
        Assert.areEqual(3.75, PilotInvoiceCalculator.lineTotal(1.5, 2.5));
    }

    @IsTest
    static void lineTotalRequiresQty() {
        try {
            PilotInvoiceCalculator.lineTotal(null, 5);
            Assert.fail('expected an exception');
        } catch (PilotInvoiceCalculator.InvoiceException e) {
            Assert.isTrue(e.getMessage().contains('required'));
        }
    }

    @IsTest
    static void invoiceTotalSumsLines() {
        List<PilotInvoiceCalculator.Line> lines = new List<PilotInvoiceCalculator.Line>{
            new PilotInvoiceCalculator.Line(2, 10),
            new PilotInvoiceCalculator.Line(1, 5)
        };
        Assert.areEqual(25.00, PilotInvoiceCalculator.invoiceTotal(lines, 0, 0));
    }

    @IsTest
    static void invoiceTotalAppliesDiscountThenTax() {
        List<PilotInvoiceCalculator.Line> lines = new List<PilotInvoiceCalculator.Line>{
            new PilotInvoiceCalculator.Line(1, 100)
        };
        // 100 - 10% = 90; + 10% tax = 99
        Assert.areEqual(99.00, PilotInvoiceCalculator.invoiceTotal(lines, 10, 10));
    }

    @IsTest
    static void invoiceTotalTreatsNullRatesAsZero() {
        List<PilotInvoiceCalculator.Line> lines = new List<PilotInvoiceCalculator.Line>{
            new PilotInvoiceCalculator.Line(3, 3)
        };
        Assert.areEqual(9.00, PilotInvoiceCalculator.invoiceTotal(lines, null, null));
    }

    @IsTest
    static void invoiceTotalOfNoLinesIsZero() {
        Assert.areEqual(0.00, PilotInvoiceCalculator.invoiceTotal(new List<PilotInvoiceCalculator.Line>(), 10, 0));
    }

    @IsTest
    static void invoiceTotalRequiresLines() {
        try {
            PilotInvoiceCalculator.invoiceTotal(null, 0, 0);
            Assert.fail('expected an exception');
        } catch (PilotInvoiceCalculator.InvoiceException e) {
            Assert.isTrue(e.getMessage().contains('required'));
        }
    }

    @IsTest
    static void invoiceTotalRejectsDiscountAbove100() {
        List<PilotInvoiceCalculator.Line> lines = new List<PilotInvoiceCalculator.Line>{
            new PilotInvoiceCalculator.Line(1, 100)
        };
        try {
            PilotInvoiceCalculator.invoiceTotal(lines, 0, 150);
            Assert.fail('expected an exception');
        } catch (PilotInvoiceCalculator.InvoiceException e) {
            Assert.isTrue(e.getMessage().contains('discountPct'));
        }
    }

    @IsTest
    static void invoiceTotalRejectsNegativeDiscount() {
        List<PilotInvoiceCalculator.Line> lines = new List<PilotInvoiceCalculator.Line>{
            new PilotInvoiceCalculator.Line(1, 100)
        };
        try {
            PilotInvoiceCalculator.invoiceTotal(lines, 0, -10);
            Assert.fail('expected an exception');
        } catch (PilotInvoiceCalculator.InvoiceException e) {
            Assert.isTrue(e.getMessage().contains('discountPct'));
        }
    }

    @IsTest
    static void invoiceTotalAllowsFullDiscount() {
        List<PilotInvoiceCalculator.Line> lines = new List<PilotInvoiceCalculator.Line>{
            new PilotInvoiceCalculator.Line(1, 100)
        };
        Assert.areEqual(0.00, PilotInvoiceCalculator.invoiceTotal(lines, 0, 100));
    }

    @IsTest
    static void invoiceTotalRejectsDiscountJustAbove100() {
        List<PilotInvoiceCalculator.Line> lines = new List<PilotInvoiceCalculator.Line>{
            new PilotInvoiceCalculator.Line(1, 100)
        };
        try {
            PilotInvoiceCalculator.invoiceTotal(lines, 0, 100.01);
            Assert.fail('expected an exception');
        } catch (PilotInvoiceCalculator.InvoiceException e) {
            Assert.isTrue(e.getMessage().contains('discountPct'));
        }
    }

    @IsTest
    static void formatMoneyUsesTwoDecimals() {
        Assert.areEqual('USD 10.50', PilotInvoiceCalculator.formatMoney(10.5, 'usd'));
    }

    @IsTest
    static void formatMoneyDefaultsToUsd() {
        Assert.areEqual('USD 3.00', PilotInvoiceCalculator.formatMoney(3, null));
    }

    @IsTest
    static void formatMoneyRequiresAmount() {
        try {
            PilotInvoiceCalculator.formatMoney(null, 'EUR');
            Assert.fail('expected an exception');
        } catch (PilotInvoiceCalculator.InvoiceException e) {
            Assert.isTrue(e.getMessage().contains('required'));
        }
    }
}
