#!/bin/bash

# Replace with your API Gateway URL from Terraform output
API_URL=$1

if [ -z "$API_URL" ]; then
  echo "Usage: ./test_api.sh <API_URL>"
  exit 1
fi

echo "--- 1. Create a Task ---"
CREATE_RES=$(curl -s -X POST "$API_URL" -H "Content-Type: application/json" -d '{"title": "Test Task", "description": "Check CRUD"}')
echo $CREATE_RES
TASK_ID=$(echo $CREATE_RES | grep -oP '(?<="id":)\d+')

echo -e "\n--- 2. List Tasks ---"
curl -s -X GET "$API_URL"

echo -e "\n--- 3. Get Task $TASK_ID ---"
curl -s -X GET "$API_URL/$TASK_ID"

echo -e "\n--- 4. Update Task $TASK_ID ---"
curl -s -X PUT "$API_URL/$TASK_ID" -H "Content-Type: application/json" -d '{"title": "Updated Task", "description": "Success", "status": "completed"}'

echo -e "\n--- 5. Delete Task $TASK_ID ---"
curl -s -X DELETE "$API_URL/$TASK_ID"

echo -e "\n--- 6. Final List ---"
curl -s -X GET "$API_URL"
