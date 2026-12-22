FROM golang:1.23.3-alpine

WORKDIR /app

COPY go.mod go.sum ./

RUN go mod tidy

COPY . .

# # Copy the Firebase credentials file
# COPY firebase-credentials.json /firebase-credentials.json

# # Set environment variable for Firebase credentials
# ENV GOOGLE_APPLICATION_CREDENTIALS=/afirebase-credentials.json


RUN go build -o main ./main.go

RUN chmod +x main

EXPOSE 4040

CMD [ "./main" ] 
