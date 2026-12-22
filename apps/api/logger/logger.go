package logger

import (
	"os"

	"github.com/sirupsen/logrus"
)

var log *logrus.Logger

func InitLogger() {
	log = logrus.New()
	log.SetFormatter(&logrus.JSONFormatter{})
	log.SetOutput(os.Stdout) // You can also set this to a file or a logging service
	log.SetLevel(logrus.InfoLevel)
}

// LogError logs an error message
func LogError(message string, err error) {
	if err != nil {
		log.WithFields(logrus.Fields{
			"error": err.Error(),
		}).Error(message)
	} else {
		log.Error(message) // Log the message without an error
	}
}

func LogInfo(message string, context ...map[string]interface{}) {
	if len(context) > 0 {
		log.WithFields(logrus.Fields(context[0])).Info(message)
	} else {
		log.Info(message)
	}
}
