package utils

import (
	"bytes"
	"fmt"
	"strconv"
	"time"

	"github.com/dukannwalaa/customer-api/assets"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/gofiber/fiber/v2"
	"github.com/jung-kurt/gofpdf"
)

func GenerateInvoice(c *fiber.Ctx, order models.Order, customer models.Customer, vendor models.Vendor) error {
	// Create a new PDF document
	pdf := gofpdf.New("P", "mm", "A4", "")
	pdf.AddPage()

	pageWidth, _ := pdf.GetPageSize()

	const logoName = "dw_logo_2.png"
	logoOpts := gofpdf.ImageOptions{
		ImageType: "PNG",
		ReadDpi:   true,
	}
	pdf.RegisterImageOptionsReader(logoName, logoOpts, bytes.NewReader(assets.LogoPNG))
	pdf.ImageOptions(logoName, 10, 10, 30, 0, false, logoOpts, 0, "")
	pdf.SetFont("Arial", "B", 18)
	pdf.CellFormat(pageWidth-20, 10, "Estimate Bill", "0", 0, "R", false, 0, "")

	pdf.SetXY(10, 30)
	customerView(pdf, customer, 30, (pageWidth-20)/2)
	orderDetails(pdf, order, 70, (pageWidth-20)/2)
	pdf.SetXY(100, 30)
	vendorView(pdf, vendor, 30, (pageWidth)/2)

	pdf.SetXY(10, 90)
	orderItemRow(pdf, order)
	addTermsAndConditions(pdf)
	// Generate PDF in memory
	var buf bytes.Buffer
	if err := pdf.Output(&buf); err != nil {
		return c.Status(fiber.StatusInternalServerError).SendString("Failed to generate PDF")
	}

	// Set response headers for PDF
	c.Set("Content-Type", "application/pdf")
	c.Set("Content-Disposition", "attachment; filename=invoice.pdf")

	// Send the PDF as a response
	return c.SendStream(&buf)
}

func truncateText(pdf *gofpdf.Fpdf, text string, maxWidth float64) string {
	if pdf.GetStringWidth(text) <= maxWidth {
		return text
	}

	ellipsis := "..."
	ellipsisWidth := pdf.GetStringWidth(ellipsis)
	truncated := ""

	for i := range text {
		truncated = text[:i]
		if pdf.GetStringWidth(truncated)+ellipsisWidth > maxWidth {
			return text[:i-1] + ellipsis
		}
	}
	return text
}

func customerView(pdf *gofpdf.Fpdf, customer models.Customer, height float64, width float64) {
	pdf.Rect(10, height, width, 40, "D")
	pdf.Ln(5)
	pdf.SetFont("Arial", "B", 12)
	pdf.Cell(5, 5, "Estimate Bill to")
	pdf.Ln(8)
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(width*.3, 5, "Name :", "0", 0, "L", false, 0, "")
	pdf.SetFont("Arial", "", 12)
	pdf.CellFormat(width*.7, 5, customer.DisplayName, "0", 0, "L", false, 0, "")
	pdf.Ln(6)
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(width*.3, 5, "Address :", "0", 0, "L", false, 0, "")
	pdf.SetFont("Arial", "", 11)
	address := fmt.Sprintf("%s, %s, %s, %s, %s", customer.AddressList[0].Line1, customer.AddressList[0].Line2, customer.AddressList[0].City, customer.AddressList[0].State, customer.AddressList[0].PostalCode)
	addressLines := pdf.SplitLines([]byte(address), width*.7)
	if len(addressLines) > 3 {
		address = fmt.Sprintf("%s\n%s\n%s...", addressLines[0], addressLines[1], addressLines[2])
	}
	pdf.MultiCell(width*.7, 5, address, "0", "L", false)
}

func vendorView(pdf *gofpdf.Fpdf, vendor models.Vendor, height float64, width float64) {
	pdf.Rect(width, height, width-10, 55, "D")
	pdf.SetXY(width, 35)
	pdf.SetFont("Arial", "B", 12)
	pdf.Cell(5, 5, "Sold By / Seller")

	pdf.SetXY(width, 43)
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(width*.3, 5, "Name :", "0", 0, "L", false, 0, "")

	pdf.SetFont("Arial", "", 12)
	pdf.CellFormat(width*.7, 5, vendor.BusinessName, "0", 0, "L", false, 0, "")

	pdf.SetXY(width, 48)
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(width*.3, 5, "Address :", "0", 0, "L", false, 0, "")

	pdf.SetFont("Arial", "", 11)
	address := vendor.BusinessAddress + " " + strconv.Itoa(vendor.BusinessPinCode)
	addressLines := pdf.SplitLines([]byte(vendor.BusinessAddress), (width-10)*.6)
	if len(addressLines) > 3 {
		address = fmt.Sprintf("%s\n%s\n%s...", addressLines[0], addressLines[1], addressLines[2])
	}
	pdf.MultiCell((width-10)*.6, 5, address, "0", "L", false)

	pdf.SetXY(width, 70)
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(width*.3, 5, "GSTIN :", "0", 0, "L", false, 0, "")

	pdf.SetFont("Arial", "", 12)
	pdf.CellFormat(width*.7, 5, vendor.GSTIN, "0", 0, "L", false, 0, "")

	pdf.SetXY(width, 78)
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(width*.3, 5, "FSSAI Licence:", "0", 0, "L", false, 0, "")

	pdf.SetFont("Arial", "", 12)
	pdf.CellFormat(width*.7, 5, vendor.FSSAI, "0", 0, "L", false, 0, "")
}

func orderDetails(pdf *gofpdf.Fpdf, order models.Order, height float64, width float64) {
	pdf.Rect(10, height, width, 15, "D")

	pdf.SetXY(10, 72)
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(width*.3, 5, "Order Id :", "0", 0, "L", false, 0, "")

	pdf.SetFont("Arial", "", 12)
	pdf.CellFormat(width*.7, 5, order.ID, "0", 0, "L", false, 0, "")

	pdf.SetXY(10, 79)
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(width*.3, 5, "Bill Date :", "0", 0, "L", false, 0, "")
	pdf.SetFont("Arial", "", 12)
	formattedDate := time.UnixMilli(order.CreatedAt).Format("02-Jan-2006")
	pdf.CellFormat(width*.7, 5, formattedDate, "0", 0, "L", false, 0, "")

}

func orderItemRow(pdf *gofpdf.Fpdf, order models.Order) {

	// Set header styles
	pdf.SetFillColor(230, 230, 230) // Light gray background
	headers := []string{"SN", "Item", "MRP", "Discount", "Qty", "GST %", "CGST", "SGST", "Total"}
	headersINR := []string{"", "", "(INR)", "(INR)", "", "", "(INR)", "(INR)", "(INR)"}
	widths := []float64{10, 55, 20, 20, 10, 15, 20, 20, 20} // Column widths in mm
	rowHeight := 8.0                                        // Fixed height for headers and rows

	pdf.SetFont("Arial", "B", 10)

	for i, header := range headers {
		pdf.CellFormat(widths[i], rowHeight, header, "1", 0, "C", true, 0, "")
	}

	pdf.Ln(-1) // Move to the next row after rendering headers

	pdf.SetFont("Arial", "B", 9)
	for i, inr := range headersINR {
		pdf.CellFormat(widths[i], 4, inr, "1", 0, "C", true, 0, "")
	}
	pdf.Ln(-1) // Move to the next row after rendering headers
	pdf.SetFont("Arial", "", 10)
	for i, product := range order.Products {
		pdf.CellFormat(widths[0], 10, fmt.Sprintf("%d", i+1), "1", 0, "C", false, 0, "") // SN
		truncatedName := truncateText(pdf, product.Name, widths[1])
		pdf.CellFormat(widths[1], 10, truncatedName, "1", 0, "L", false, 0, "")                                            // Item Name
		pdf.CellFormat(widths[2], 10, fmt.Sprintf("%.2f", product.Price), "1", 0, "R", false, 0, "")                       // MRP
		pdf.CellFormat(widths[3], 10, fmt.Sprintf("%.2f", product.Price-product.DiscountPrice), "1", 0, "R", false, 0, "") // Discount
		pdf.CellFormat(widths[4], 10, strconv.Itoa(product.Quantity), "1", 0, "C", false, 0, "")                           // Quantity
		pdf.CellFormat(widths[5], 10, fmt.Sprintf("%.2f", float64(product.TaxRate)), "1", 0, "R", false, 0, "")            // GST %
		cgst := (product.DiscountPrice * float64(product.TaxRate) / 100) / 2
		sgst := (product.DiscountPrice * float64(product.TaxRate) / 100) / 2
		pdf.CellFormat(widths[6], 10, fmt.Sprintf("%.2f", cgst), "1", 0, "R", false, 0, "") // CGST
		pdf.CellFormat(widths[7], 10, fmt.Sprintf("%.2f", sgst), "1", 0, "R", false, 0, "") // SGST// SGST
		total := (product.DiscountPrice) * float64(product.Quantity)
		pdf.CellFormat(widths[8], 10, fmt.Sprintf("%.2f", total), "1", 0, "R", false, 0, "") // Total
		pdf.Ln(-1)
	}

	//Add Delivery Charge
	//only when delivery charge is not zero
	if order.DeliveryCharge != 0 {
		pdf.CellFormat(widths[0], 10, "", "1", 0, "C", false, 0, "")                // SN
		pdf.CellFormat(widths[1], 10, "Delivery Charge", "1", 0, "L", false, 0, "") // Item Name
		pdf.CellFormat(widths[2], 10, "", "1", 0, "R", false, 0, "")                // MRP
		pdf.CellFormat(widths[3], 10, "", "1", 0, "R", false, 0, "")                // Discount

		pdf.CellFormat(widths[4], 10, "", "1", 0, "C", false, 0, "") // Quantity
		pdf.CellFormat(widths[5], 10, "", "1", 0, "R", false, 0, "") // GST %

		pdf.CellFormat(widths[6], 10, "", "1", 0, "R", false, 0, "")                                        // CGST
		pdf.CellFormat(widths[7], 10, "", "1", 0, "R", false, 0, "")                                        // SGST// SGST
		pdf.CellFormat(widths[8], 10, fmt.Sprintf("%.2f", order.DeliveryCharge), "1", 0, "R", false, 0, "") // Total
		pdf.Ln(-1)
	}

	//Add Platform Fee
	//only when platform fee is not zero
	if order.PlatformFee != 0 {
		pdf.CellFormat(widths[0], 10, "", "1", 0, "C", false, 0, "")             // SN
		pdf.CellFormat(widths[1], 10, "Platform Fee", "1", 0, "L", false, 0, "") // Item Name
		pdf.CellFormat(widths[2], 10, "", "1", 0, "R", false, 0, "")             // MRP
		pdf.CellFormat(widths[3], 10, "", "1", 0, "R", false, 0, "")             // Discount

		pdf.CellFormat(widths[4], 10, "", "1", 0, "C", false, 0, "") // Quantity
		pdf.CellFormat(widths[5], 10, "", "1", 0, "R", false, 0, "") // GST %

		pdf.CellFormat(widths[6], 10, "", "1", 0, "R", false, 0, "")                                              // CGST
		pdf.CellFormat(widths[7], 10, "", "1", 0, "R", false, 0, "")                                              // SGST// SGST
		pdf.CellFormat(widths[8], 10, fmt.Sprintf("%.2f", float64(order.PlatformFee)), "1", 0, "R", false, 0, "") // Total
		pdf.Ln(-1)
	}

	// Add a bottom border to the last row
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(widths[0]+10, 10, "Total", "1", 0, "C", false, 0, "") // SN
	pdf.CellFormat(widths[1]-10, 10, "", "1", 0, "L", false, 0, "")      // Item Name
	pdf.CellFormat(widths[2], 10, "", "1", 0, "R", false, 0, "")         // MRP
	pdf.CellFormat(widths[3], 10, "", "1", 0, "R", false, 0, "")         // Discount
	totalQuantity := 0
	for _, product := range order.Products {
		totalQuantity += product.Quantity
	}
	pdf.CellFormat(widths[4], 10, strconv.Itoa(totalQuantity), "1", 0, "C", false, 0, "") // Quantity
	pdf.CellFormat(widths[5], 10, "", "1", 0, "R", false, 0, "")                          // GST %
	totalCGST := 0.0
	for _, product := range order.Products {
		totalCGST += (product.DiscountPrice * float64(product.TaxRate) / 100) / 2
	}
	totalSGST := 0.0
	for _, product := range order.Products {
		totalSGST += (product.DiscountPrice * float64(product.TaxRate) / 100) / 2
	}
	pdf.CellFormat(widths[6], 10, fmt.Sprintf("%.2f", totalCGST), "1", 0, "R", false, 0, "") // CGST
	pdf.CellFormat(widths[7], 10, fmt.Sprintf("%.2f", totalSGST), "1", 0, "R", false, 0, "") // SGST// SGST
	total := 0.0
	for _, product := range order.Products {
		total += (product.DiscountPrice) * float64(product.Quantity)
	}
	// Add Delivery Charge and Platform Fee
	total += order.DeliveryCharge + float64(order.PlatformFee)
	pdf.CellFormat(widths[8], 10, fmt.Sprintf("%.2f", total), "1", 0, "R", false, 0, "") // Total
	pdf.Ln(-1)

	pdf.SetFont("Arial", "", 11)
	pdf.CellFormat(190, 10, fmt.Sprintf("Amount in words: %s", AmountInWords(total)), "1", 0, "R", false, 0, "") // Total
	pdf.Ln(-1)
}
func addTermsAndConditions(pdf *gofpdf.Fpdf) {
	pdf.SetFont("Arial", "B", 11)
	pdf.Ln(5)
	pdf.Cell(190, 5, "TERMS AND CONDITIONS")
	pdf.Ln(8)

	pdf.SetFont("Arial", "", 10)
	pdf.MultiCell(190, 5, "No Return Policy: Goods once sold are not returnable or refundable.", "0", "L", false)
	pdf.Ln(2)
	pdf.MultiCell(190, 5, "Taxes: All prices include applicable taxes (CGST and SGST).", "0", "L", false)
	pdf.Ln(2)
	pdf.MultiCell(190, 5, "Jurisdiction: In case of disputes, the jurisdiction will be Hardoi(Uttar Pradesh).", "0", "L", false)
	pdf.Ln(2)
}
