#ifndef LINKED_STACK_H
#define LINKED_STACK_H

typedef struct Node {
    int data;
    struct Node* next;
} Node;

typedef struct {
    Node* top;
} LinkedStack;

void initStack(LinkedStack* s);
int isEmpty(LinkedStack* s);
void push(LinkedStack* s, int value);
int pop(LinkedStack* s, int* outValue);
int peek(LinkedStack* s, int* outValue);
void printStack(LinkedStack* s);
void clearStack(LinkedStack* s);

#endif
