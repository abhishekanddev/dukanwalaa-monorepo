package utils

import (
	"context"

	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

func UpdateAndReturnDocument(collection *mongo.Collection, filter, update bson.M) (*mongo.SingleResult, error) {

	// Set options to return the updated document
	opts := options.FindOneAndUpdate().SetReturnDocument(options.After)

	// Perform the update
	result := collection.FindOneAndUpdate(context.Background(), filter, update, opts)
	// logger.LogInfo(result.Err().Error())
	return result, nil
}
