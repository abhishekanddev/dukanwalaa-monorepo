package datatbase

//Auth related queries
const (
	SelectUserFromMobile = "SELECT id FROM customers WHERE mobile=$1"
	SaveUserMobile       = `INSERT INTO customers (mobile,reference) VALUES ($1,$2)`
	UpdateCustomer       = `UPDATE customers SET firstName=$1, lastName=$2,displayName=$3,email=$4, WHERE id=$5`
)
