#include <stdio.h>

#define MAX_SIZE 100

typedef struct {
    int data[MAX_SIZE];
    int top;
} ArrayStack;

void initStack(ArrayStack *s) {
    s->top = -1;
}

int isEmpty(ArrayStack *s) {
    return s->top == -1;
}

int isFull(ArrayStack *s) {
    return s->top == MAX_SIZE - 1;
}

int push(ArrayStack *s, int value) {
    if (isFull(s)) {
        return 0;
    }
    s->data[++(s->top)] = value;
    return 1;
}

int pop(ArrayStack *s, int *outValue) {
    if (isEmpty(s)) {
        return 0;
    }
    *outValue = s->data[(s->top)--];
    return 1;
}

int peek(ArrayStack *s, int *outValue) {
    if (isEmpty(s)) {
        return 0;
    }
    *outValue = s->data[s->top];
    return 1;
}

void printStack(ArrayStack *s) {
    int i;
    printf("TOP -> ");
    if (isEmpty(s)) {
        printf("(empty)\n");
        return;
    }

    for (i = s->top; i >= 0; --i) {
        printf("%d", s->data[i]);
        if (i > 0) {
            printf(" -> ");
        }
    }
    printf("\n");
}

void clearInputBuffer(void) {
    int ch;
    while ((ch = getchar()) != '\n' && ch != EOF) {
    }
}

void printMenu(void) {
    printf("\n===== 배열 스택 메뉴 =====\n");
    printf("1. Push\n");
    printf("2. Pop\n");
    printf("3. Peek\n");
    printf("4. 스택 출력\n");
    printf("0. 종료\n");
    printf("메뉴 선택: ");
}

int main(void) {
    ArrayStack stack;
    int menu;
    int value;

    initStack(&stack);

    while (1) {
        printMenu();

        if (scanf("%d", &menu) != 1) {
            printf("숫자를 입력해주세요.\n");
            clearInputBuffer();
            continue;
        }

        switch (menu) {
            case 1:
                printf("Push할 값: ");
                if (scanf("%d", &value) != 1) {
                    printf("숫자를 입력해주세요.\n");
                    clearInputBuffer();
                    break;
                }
                if (push(&stack, value)) {
                    printf("%d Push 완료\n", value);
                } else {
                    printf("스택이 가득 찼습니다.\n");
                }
                printStack(&stack);
                break;

            case 2:
                if (pop(&stack, &value)) {
                    printf("Pop 결과: %d\n", value);
                } else {
                    printf("스택이 비어 있습니다.\n");
                }
                printStack(&stack);
                break;

            case 3:
                if (peek(&stack, &value)) {
                    printf("현재 Top: %d\n", value);
                } else {
                    printf("스택이 비어 있습니다.\n");
                }
                break;

            case 4:
                printStack(&stack);
                break;

            case 0:
                printf("프로그램을 종료합니다.\n");
                return 0;

            default:
                printf("잘못된 메뉴입니다. 0~4 사이 숫자를 입력하세요.\n");
                break;
        }
    }
}
