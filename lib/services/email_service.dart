import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailService {
  // REPLACE WITH YOUR GMAIL DETAILS
  final String _username = 'vitalprotect.mad2520@gmail.com';
  final String _password = 'atzl qved ehur wjcx'; // Your 16-digit App Password
  
  Future<bool> sendOtpEmail(String recipientEmail, String otp) async {
    // 1. Configure the SMTP server (Gmail)
    final smtpServer = gmail(_username, _password);

    // 2. Create the Message (UPDATED NAME)
    final message = Message()
      ..from = Address(_username, 'VitalProtect App') // Changed Name
      ..recipients.add(recipientEmail)
      ..subject = 'VitalProtect: Your Verification Code' // Changed Subject
      ..text = 'Your One-Time Password (OTP) is: $otp\n\nPlease enter this code in the app to verify your identity.\n\n- The VitalProtect Team'; // Changed Body

    try {
      // 3. Send the Email
      final sendReport = await send(message, smtpServer);
      print('Message sent: ' + sendReport.toString());
      return true;
    } on MailerException catch (e) {
      print('Message not sent.');
      print(e.toString());
      for (var p in e.problems) {
        print('Problem: ${p.code}: ${p.msg}');
      }
      return false;
    }
  }
}