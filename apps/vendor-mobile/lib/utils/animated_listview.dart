import 'package:flutter/material.dart';

class AnimatedListView<T> extends StatefulWidget {
  final List<T> items;
  final Widget Function(BuildContext, T, Animation<double>) itemBuilder;
  final int itemCount;

  AnimatedListView({
    required this.items,
    required this.itemBuilder,
    required this.itemCount,
  });

  @override
  _AnimatedListViewState<T> createState() => _AnimatedListViewState<T>();
}

class _AnimatedListViewState<T> extends State<AnimatedListView<T>> {
  late GlobalKey<AnimatedListState> _animatedListKey;

  @override
  void initState() {
    super.initState();
    _animatedListKey = GlobalKey<AnimatedListState>();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedList(
      key: _animatedListKey,
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(bottom: 10),
      initialItemCount: widget.itemCount,
      itemBuilder: (context, index, animation) {
        return FadeTransition(
            opacity: animation,
            child: widget.itemBuilder(context, widget.items[index], animation));
      },
    );
  }
}
