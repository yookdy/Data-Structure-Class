#include <stdio.h>
#include <stdlib.h>

#include "linked_stack.h"

void initStack(LinkedStack* s) {
    s->top = NULL;
}

int isEmpty(LinkedStack* s) {
    return s->top == NULL;
}

void push(LinkedStack* s, int value) {
    Node* newNode = (Node*)malloc(sizeof(Node));
    if (newNode == NULL) {
        printf("메모리 할당 실패\n");
        return;
    }

    newNode->data = value;
    newNode->next = s->top;
    s->top = newNode;
}

int pop(LinkedStack* s, int* outValue) {
    if (isEmpty(s)) {
        return 0;
    }

    Node* temp = s->top;
    *outValue = temp->data;
    s->top = temp->next;
    free(temp);
    return 1;
}

int peek(LinkedStack* s, int* outValue) {
    if (isEmpty(s)) {
        return 0;
    }

    *outValue = s->top->data;
    return 1;
}

void printStack(LinkedStack* s) {
    Node* current = s->top;
    printf("TOP -> ");

    if (current == NULL) {
        printf("(empty)\n");
        return;
    }

    while (current != NULL) {
        printf("%d", current->data);
        if (current->next != NULL) {
            printf(" -> ");
        }
        current = current->next;
    }
    printf("\n");
}

void clearStack(LinkedStack* s) {
    Node* current = s->top;
    while (current != NULL) {
        Node* next = current->next;
        free(current);
        current = next;
    }
    s->top = NULL;
}
