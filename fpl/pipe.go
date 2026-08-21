package fpl

type Pipe[T any] struct {
	value T
}

func (p Pipe[T]) Unwrap() T {
	return p.value
}

func (p Pipe[T]) Then[U any](f func(T) U) Pipe[U] {
	return Pipe[U]{value: f(p.value)}
}

func Pipe1[A, B any](in A, f func(A) B) B {
	p := Pipe[A]{value: in}
	return p.Then(f).Unwrap()
}

func Pipe2[A, B, C any](in A, f1 func(A) B, f2 func(B) C) C {
	p := Pipe[A]{value: in}
	return p.Then(f1).Then(f2).Unwrap()
}

func Pipe3[A, B, C, D any](in A, f1 func(A) B, f2 func(B) C, f3 func(C) D) D {
	p := Pipe[A]{value: in}
	return p.Then(f1).Then(f2).Then(f3).Unwrap()
}
