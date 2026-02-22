resource "aws_api_gateway_rest_api" "todo_api" {
  name        = "${var.project_name}-api"
  description = "To-Do REST API"
}

resource "aws_api_gateway_resource" "tasks" {
  rest_api_id = aws_api_gateway_rest_api.todo_api.id
  parent_id   = aws_api_gateway_rest_api.todo_api.root_resource_id
  path_part   = "tasks"
}

# GET /tasks and POST /tasks
resource "aws_api_gateway_method" "tasks_method" {
  for_each      = toset(["GET", "POST"])
  rest_api_id   = aws_api_gateway_rest_api.todo_api.id
  resource_id   = aws_api_gateway_resource.tasks.id
  http_method   = each.value
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "tasks_integration" {
  for_each                = aws_api_gateway_method.tasks_method
  rest_api_id             = aws_api_gateway_rest_api.todo_api.id
  resource_id             = aws_api_gateway_resource.tasks.id
  http_method             = each.value.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.todo_api.invoke_arn
}

# /tasks/{id}
resource "aws_api_gateway_resource" "task_id" {
  rest_api_id = aws_api_gateway_rest_api.todo_api.id
  parent_id   = aws_api_gateway_resource.tasks.id
  path_part   = "{id}"
}

resource "aws_api_gateway_method" "task_id_method" {
  for_each      = toset(["GET", "PUT", "DELETE"])
  rest_api_id   = aws_api_gateway_rest_api.todo_api.id
  resource_id   = aws_api_gateway_resource.task_id.id
  http_method   = each.value
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "task_id_integration" {
  for_each                = aws_api_gateway_method.task_id_method
  rest_api_id             = aws_api_gateway_rest_api.todo_api.id
  resource_id             = aws_api_gateway_resource.task_id.id
  http_method             = each.value.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.todo_api.invoke_arn
}

resource "aws_api_gateway_deployment" "todo" {
  depends_on = [
    aws_api_gateway_integration.tasks_integration,
    aws_api_gateway_integration.task_id_integration
  ]

  rest_api_id = aws_api_gateway_rest_api.todo_api.id
}

resource "aws_api_gateway_stage" "todo" {
  deployment_id = aws_api_gateway_deployment.todo.id
  rest_api_id   = aws_api_gateway_rest_api.todo_api.id
  stage_name    = "prod"
}

resource "aws_lambda_permission" "apigw_lambda" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.todo_api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.todo_api.execution_arn}/*/*"
}

output "api_url" {
  value = "${aws_api_gateway_stage.todo.invoke_url}/tasks"
}
