/**
 * Invoice arithmetic for the agent pipeline pilot.
 */
public with sharing class PilotInvoiceCalculator {
    public class InvoiceException extends Exception {
    }

    public class Line {
        public Decimal qty;
        public Decimal unitPrice;

        public Line(Decimal qty, Decimal unitPrice) {
            this.qty = qty;
            this.unitPrice = unitPrice;
        }
    }

    /**
     * Total for one invoice line.
     */
    public static Decimal lineTotal(Decimal qty, Decimal unitPrice) {
        if (qty == null || unitPrice == null) {
            throw new InvoiceException('qty and unitPrice are required');
        }
        return qty * unitPrice;
    }

    /**
     * Invoice total: sum of lines, minus a percentage discount, plus tax on the
     * discounted amount. Rounded to 2 decimal places.
     * discountPct must be between 0 and 100 (inclusive); null means no discount.
     * Throws InvoiceException if discountPct is outside that range.
     */
    public static Decimal invoiceTotal(List<Line> lines, Decimal taxRatePct, Decimal discountPct) {
        if (lines == null) {
            throw new InvoiceException('lines are required');
        }
        if (discountPct != null && (discountPct < 0 || discountPct > 100)) {
            throw new InvoiceException('discountPct must be between 0 and 100');
        }
        Decimal subtotal = 0;
        for (Line l : lines) {
            subtotal += lineTotal(l.qty, l.unitPrice);
        }
        Decimal discount = subtotal * (discountPct == null ? 0 : discountPct) / 100;
        Decimal afterDiscount = subtotal - discount;
        Decimal tax = afterDiscount * (taxRatePct == null ? 0 : taxRatePct) / 100;
        return (afterDiscount + tax).setScale(2, System.RoundingMode.HALF_UP);
    }

    /**
     * Formats an amount as "<currency> <amount>" with 2 decimal places,
     * for example "USD 10.50".
     */
    public static String formatMoney(Decimal amount, String currencyCode) {
        if (amount == null) {
            throw new InvoiceException('amount is required');
        }
        String code = String.isBlank(currencyCode) ? 'USD' : currencyCode.toUpperCase();
        return code + ' ' + String.valueOf(amount.setScale(2, System.RoundingMode.DOWN));
    }
}
