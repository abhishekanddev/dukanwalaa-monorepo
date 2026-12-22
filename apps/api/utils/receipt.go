package utils

import (
	"bytes"
	"fmt"
	"strconv"
	"time"

	"github.com/dukannwalaa/customer-api/models"
	"github.com/gofiber/fiber/v2"
	"github.com/jung-kurt/gofpdf"
)

func GenerateReceipt(c *fiber.Ctx, order models.Order, vendor models.Vendor) error {
	// Create a new PDF document
	pdf := gofpdf.New("P", "mm", "A4", "")
	pdf.AddPage()

	pageWidth, _ := pdf.GetPageSize()

	// logoPath := "assets/icons/dw_logo_2.png"
	// pdf.ImageOptions(logoPath, 10, 10, 30, 0, false, gofpdf.ImageOptions{
	// 	ReadDpi: true,
	// }, 0, "")
	pdf.SetFont("Arial", "B", 18)
	pdf.CellFormat(pageWidth-20, 10, "Receipt", "0", 0, "R", false, 0, "")

	pdf.SetXY(10, 30)
	customerViewReceipt(pdf, order, 30, (pageWidth-20)/2)
	orderDetailsReceipt(pdf, order, 70, (pageWidth-20)/2)
	pdf.SetXY(100, 30)
	vendorViewReceipt(pdf, vendor, 30, (pageWidth)/2)
	pdf.SetXY(10, 90)
	orderItemReceiptRow(pdf, order)
	addTermsAndConditionsReceipt(pdf)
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

func customerViewReceipt(pdf *gofpdf.Fpdf, order models.Order, height float64, width float64) {
	pdf.Rect(10, height, width, 40, "D")
	pdf.Ln(5)
	pdf.SetFont("Arial", "B", 12)
	pdf.Cell(5, 5, "Customer details")
	pdf.Ln(8)
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(width*.3, 5, "Name :", "0", 0, "L", false, 0, "")
	pdf.SetFont("Arial", "", 12)
	pdf.CellFormat(width*.7, 5, order.Name, "0", 0, "L", false, 0, "")
	pdf.Ln(6)
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(width*.3, 5, "Address :", "0", 0, "L", false, 0, "")
	pdf.SetFont("Arial", "", 11)
	pdf.MultiCell(width*.7, 5, order.Address, "0", "L", false)
}

func vendorViewReceipt(pdf *gofpdf.Fpdf, vendor models.Vendor, height float64, width float64) {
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
	pdf.CellFormat(width*.3, 5, "Mobile :", "0", 0, "L", false, 0, "")

	pdf.SetFont("Arial", "", 12)
	pdf.CellFormat(width*.7, 5, vendor.BusinessMobile, "0", 0, "L", false, 0, "")
}

func orderDetailsReceipt(pdf *gofpdf.Fpdf, order models.Order, height float64, width float64) {
	pdf.Rect(10, height, width, 15, "D")

	pdf.SetXY(10, 72)
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(width*.3, 5, "Order Id :", "0", 0, "L", false, 0, "")

	pdf.SetFont("Arial", "", 12)
	pdf.CellFormat(width*.7, 5, order.ID, "0", 0, "L", false, 0, "")

	pdf.SetXY(10, 79)
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(width*.3, 5, "Order Date :", "0", 0, "L", false, 0, "")
	pdf.SetFont("Arial", "", 12)
	formattedDate := time.UnixMilli(order.CreatedAt).Format("02-Jan-2006")
	pdf.CellFormat(width*.7, 5, formattedDate, "0", 0, "L", false, 0, "")

}

func orderItemReceiptRow(pdf *gofpdf.Fpdf, order models.Order) {

	// Set header styles
	pdf.SetFillColor(230, 230, 230) // Light gray background
	headers := []string{"SN", "Item", "Qty", "MRP", "Discount", "Total"}

	widths := []float64{10, 110, 10, 20, 20, 20} // Column widths in mm
	rowHeight := 8.0                             // Fixed height for headers and rows

	pdf.SetFont("Arial", "B", 10)

	for i, header := range headers {
		pdf.CellFormat(widths[i], rowHeight, header, "1", 0, "C", true, 0, "")
	}

	pdf.SetFont("Arial", "B", 9)

	pdf.Ln(-1) // Move to the next row after rendering headers
	pdf.SetFont("Arial", "", 10)
	for i, product := range order.Products {
		pdf.CellFormat(widths[0], 10, fmt.Sprintf("%d", i+1), "1", 0, "C", false, 0, "") // SN
		truncatedName := truncateText(pdf, product.Name, widths[1])
		pdf.CellFormat(widths[1], 10, truncatedName, "1", 0, "L", false, 0, "")                                            // Item Name
		pdf.CellFormat(widths[2], 10, strconv.Itoa(product.Quantity), "1", 0, "C", false, 0, "")                           // Quantity
		pdf.CellFormat(widths[3], 10, fmt.Sprintf("%.2f", product.Price), "1", 0, "R", false, 0, "")                       // MRP
		pdf.CellFormat(widths[4], 10, fmt.Sprintf("%.2f", product.Price-product.DiscountPrice), "1", 0, "R", false, 0, "") // Discount

		total := (product.DiscountPrice) * float64(product.Quantity)
		pdf.CellFormat(widths[5], 10, fmt.Sprintf("%.2f", total), "1", 0, "R", false, 0, "") // Total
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

		pdf.CellFormat(widths[5], 10, fmt.Sprintf("%.2f", order.DeliveryCharge), "1", 0, "R", false, 0, "") // Total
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

		pdf.CellFormat(widths[5], 10, fmt.Sprintf("%.2f", float64(order.PlatformFee)), "1", 0, "R", false, 0, "") // Total
		pdf.Ln(-1)
	}
	// Add a bottom border to the last row
	pdf.SetFont("Arial", "B", 12)
	pdf.CellFormat(widths[0]+110, 10, "Total", "1", 0, "L", false, 0, "") // SN
	// pdf.CellFormat(widths[1]-10, 10, "", "1", 0, "L", false, 0, "")      // Item Name
	// pdf.CellFormat(widths[2], 10, "", "1", 0, "R", false, 0, "")         // MRP
	// pdf.CellFormat(widths[3], 10, "", "1", 0, "R", false, 0, "")         // Discount
	totalQuantity := 0
	for _, product := range order.Products {
		totalQuantity += product.Quantity
	}
	pdf.CellFormat(widths[2], 10, strconv.Itoa(totalQuantity), "1", 0, "C", false, 0, "") // Quantity
	total := 0.0
	for _, product := range order.Products {
		total += (product.DiscountPrice) * float64(product.Quantity)
	}
	// Add Delivery Charge and Platform Fee
	total += order.DeliveryCharge + float64(order.PlatformFee)
	pdf.CellFormat(60, 10, fmt.Sprintf("%.2f", total), "1", 0, "R", false, 0, "") // Total
	pdf.Ln(-1)
	pdf.SetFont("Arial", "", 11)
	pdf.CellFormat(190, 10, fmt.Sprintf("Amount in words: %s", AmountInWords(total)), "1", 0, "R", false, 0, "") // Total
	pdf.Ln(-1)
}
func addTermsAndConditionsReceipt(pdf *gofpdf.Fpdf) {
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
