enum Sender { user, bot }

class Message {
  final String text;
  final Sender sender;
  final DateTime timestamp;

  Message({
    required this.text,
    required this.sender,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}
