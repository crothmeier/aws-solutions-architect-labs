# Lab 18: Step Functions - Practice Questions

### Question 1
When should you use Standard vs Express workflows?
**A)** Standard for long-running (>5 min), Express for high-volume short tasks
**B)** Express for all workflows
**C)** Standard for high-volume only
**D)** No difference
**Answer: A** - Standard supports up to 1 year, exactly-once. Express is for <5 min, at-least-once.

### Question 2
How do you implement retry logic in Step Functions?
**A)** Write retry code in Lambda
**B)** Use Retry field in state definition
**C)** Use CloudWatch Events
**D)** Not possible
**Answer: B** - Retry is built-in with configurable backoff.

### Question 3
What is the Parallel state used for?
**A)** Sequential execution
**B)** Execute multiple branches concurrently
**C)** Loop through items
**D)** Wait for completion
**Answer: B** - Parallel executes branches simultaneously.

### Question 4
How do you implement human approval in workflows?
**A)** Use Wait state
**B)** Use Task Token with .waitForTaskToken
**C)** Use Lambda polling
**D)** Not supported
**Answer: B** - Task tokens enable callbacks for human approval.

### Question 5
What is the maximum execution time for Standard workflows?
**A)** 5 minutes
**B)** 15 minutes
**C)** 1 day
**D)** 1 year
**Answer: D** - Standard workflows can run up to 1 year.

### Question 6
How are errors handled in Step Functions?
**A)** Only in Lambda
**B)** Using Catch and Retry in state definitions
**C)** Automatic only
**D)** Not supported
**Answer: B** - Use Catch for error handling, Retry for transient failures.

### Question 7
What is the Choice state used for?
**A)** Parallel execution
**B)** Conditional branching based on input
**C)** Waiting
**D)** Terminal state
**Answer: B** - Choice enables conditional logic.

### Question 8
How do you iterate over an array in Step Functions?
**A)** Use Parallel state
**B)** Use Map state
**C)** Write Lambda loop
**D)** Not possible
**Answer: B** - Map state processes array items.

### Question 9
What services can Step Functions directly integrate with?
**A)** Only Lambda
**B)** Lambda, DynamoDB, SNS, SQS, and 200+ services
**C)** Only AWS services
**D)** Limited to compute services
**Answer: B** - Step Functions has native integrations with many AWS services.

### Question 10
How is Step Functions pricing calculated?
**A)** Per execution
**B)** Per state transition
**C)** Per hour
**D)** Flat rate
**Answer: B** - Standard: $0.025 per 1,000 transitions. Express: per request + duration.

## Resources
- [Step Functions Developer Guide](https://docs.aws.amazon.com/step-functions/)
