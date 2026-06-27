import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class LoadUsers extends HomeEvent {
  final int count;
  const LoadUsers({this.count = 20});

  @override
  List<Object?> get props => [count];
}

class RefreshUsers extends HomeEvent {
  final int count;
  const RefreshUsers({this.count = 20});

  @override
  List<Object?> get props => [count];
}
