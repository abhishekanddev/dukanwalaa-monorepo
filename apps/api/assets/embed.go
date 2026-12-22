package assets

import _ "embed"

// LogoPNG embeds the invoice logo so PDF generation works in serverless environments.
//
//go:embed icons/dw_logo_2.png
var LogoPNG []byte
