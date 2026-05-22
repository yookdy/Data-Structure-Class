#include <stdint.h>
#include <stdlib.h>

/* 공유 라이브러리에서 사용할 심볼을 내보내기 위한 매크로입니다. */
#ifdef _WIN32
#define EXPORT __declspec(dllexport)
#else
#define EXPORT
#endif

/*
 * 하노이 이동 경로를 재귀적으로 buffer에 저장합니다.
 * [from1, to1, from2, to2, ...].
 */
static void solve_hanoi(
    int n,
    int from,
    int aux,
    int to,
    int *buffer,
    int *index
) {
    if (n <= 0) {
        return;
    }

    /* 위의 n-1개 원판을 보조 기둥으로 이동 */
    solve_hanoi(n - 1, from, to, aux, buffer, index);

    /* 현재 한 번의 이동(from -> to) 기록 */
    buffer[*index] = from;
    (*index)++;
    buffer[*index] = to;
    (*index)++;

    /* 보조 기둥의 n-1개 원판을 목적 기둥으로 이동 */
    solve_hanoi(n - 1, aux, from, to, buffer, index);
}

/*
 * 힙에 할당된 이동 경로 배열(int)을 반환합니다.
 * 호출자는 free_hanoi_moves()로 반드시 메모리를 해제해야 합니다.
 */
EXPORT int *get_hanoi_moves(int n, int *move_count) {
    /* 잘못된 입력 방어: 과도한 메모리 할당을 막기 위해 n 상한을 둡니다. */
    if (move_count == NULL || n <= 0 || n > 20) {
        return NULL;
    }

    /* 총 이동 횟수 = 2^n - 1 */
    int64_t count64 = ((int64_t)1 << n) - 1;
    if (count64 > INT32_MAX) {
        return NULL;
    }

    int count = (int)count64;
    int total_slots = count * 2;
    int *result = (int *)malloc(sizeof(int) * (size_t)total_slots);
    if (result == NULL) {
        return NULL;
    }

    int index = 0;
    solve_hanoi(n, 1, 2, 3, result, &index);
    *move_count = count;
    return result;
}

/* get_hanoi_moves()가 반환한 메모리를 해제합니다. */
EXPORT void free_hanoi_moves(int *moves) {
    if (moves != NULL) {
        free(moves);
    }
}
