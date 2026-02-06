class TelegramSettings {
  TelegramSettings({
    required this.botToken,
    required this.chatId,
  });

  final String botToken;
  final String chatId;

  bool get isConfigured => botToken.trim().isNotEmpty && chatId.trim().isNotEmpty;

  TelegramSettings copyWith({
    String? botToken,
    String? chatId,
  }) {
    return TelegramSettings(
      botToken: botToken ?? this.botToken,
      chatId: chatId ?? this.chatId,
    );
  }
}
