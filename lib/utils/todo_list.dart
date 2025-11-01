
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class TodoList extends StatefulWidget {
  const TodoList({
    super.key,
    required this.taskName,
    required this.taskDone,
    required this.isPinned,
    required this.onChanged,
    required this.deleteFun,
    required this.pinFun,
  });

  final String taskName;
  final bool taskDone;
  final bool isPinned;
  final Function(bool?)? onChanged;
  final Function(BuildContext)? deleteFun;
  final Function(BuildContext)? pinFun;

  @override
  State<TodoList> createState() => _TodoListState();
}

class _TodoListState extends State<TodoList>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _scaleAnimation = TweenSequence([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.9,
          end: 1.05,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.05,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 30,
      ),
    ]).animate(_controller);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void triggerPinAnimation() {
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Slidable(
        endActionPane: ActionPane(
          motion: const StretchMotion(),
          children: [
            SlidableAction(
              onPressed: widget.deleteFun,
              icon: CupertinoIcons.delete,
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              borderRadius: BorderRadius.circular(16),
              label: 'Delete',
            ),
            SlidableAction(
              onPressed: (context) {
                widget.pinFun?.call(context);
                triggerPinAnimation();
              },
              backgroundColor: widget.isPinned
                  ? Colors.grey.shade400
                  : Colors.blueAccent,
              foregroundColor: Colors.white,
              icon: widget.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
              label: widget.isPinned ? 'Unpin' : 'Pin',
              borderRadius: BorderRadius.circular(16),
            ),
          ],
        ),
        child: SlideTransition(
          position: _slideAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              decoration: BoxDecoration(
                color: widget.taskDone
                    ? Colors.white.withOpacity(0.25)
                    : Colors.white10,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: widget.taskDone
                      ? Colors.white.withOpacity(0.2)
                      : Colors.white.withOpacity(0.4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  Checkbox(
                    value: widget.taskDone,
                    onChanged: widget.onChanged,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    activeColor: Colors.deepPurpleAccent,
                    side: const BorderSide(color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      widget.taskName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        decoration: widget.taskDone
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        decorationColor: Colors.amberAccent,
                        decorationThickness: 2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (widget.isPinned)
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(
                        CupertinoIcons.pin_fill,
                        color: Colors.amberAccent,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
