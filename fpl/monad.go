package fpl

type Monad[T any] struct {
	value T
}

func Pure[T any](value T) Monad[T] {
	return Monad[T]{value: value}
}

func (m Monad[T]) Flatmap[U any](f func(T) Monad[U]) Monad[U] {
	return f(m.value)
}

func (m Monad[T]) Unwrap() T {
	return m.value
}
