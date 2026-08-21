package main

import (
	"errors"
	"fmt"

	"github.com/zodimo/go-fpl/either"
	"github.com/zodimo/go-fpl/maybe"
)

func ComputeOption[A, B any](in A, f func(A) maybe.Maybe[B]) maybe.Maybe[B] {
	return f(in)
}

func ComputeTry[A, B, E any](in A, f func(A) either.Either[E, B]) either.Either[E, B] {
	return f(in)
}

func DevideSafe(a float32, b float32) maybe.Maybe[float32] {
	if b == 0 {
		return maybe.None[float32]()
	}
	return maybe.Some(a / b)
}

func DevideTry(a float32, b float32) either.Either[error, float32] {
	if b == 0 {
		return either.Left[error, float32](errors.New("Cannot devide by Zero"))
	}
	return either.Right[error, float32](a / b)
}

func main() {
	fmt.Printf("Safe devide 5 / 0: %s\n", DevideSafe(5, 0))
	fmt.Printf("Safe devide 5 / 2: %s\n", DevideSafe(5, 2))
	fmt.Printf("try devide 5 / 0: %s\n", DevideTry(5, 0))
	fmt.Printf("try devide 5 / 2: %s\n", DevideTry(5, 2))
}
