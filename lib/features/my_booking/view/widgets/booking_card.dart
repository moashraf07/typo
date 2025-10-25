import 'package:flutter/material.dart';
import 'package:real_state_app/core/extensions/context_extensions.dart';

class BookingCard extends StatelessWidget {
  final String serviceName;
  final String bookingDate;
  final String bookingTime;
  final String status;
  final String? notes;
  final String userName;
  final String userPhone;
  final int bookingId;

  const BookingCard({
    super.key,
    required this.serviceName,
    required this.bookingDate,
    required this.bookingTime,
    required this.status,
    this.notes,
    required this.userName,
    required this.userPhone,
    required this.bookingId,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (status.toLowerCase()) {
      case 'confirmed':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        statusText = context.tr('confirmed');
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        statusText = context.tr('cancelled');
        break;
      case 'pending':
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
        statusText = context.tr('pending');
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help;
        statusText = status;
    }

    return Card(
      color: Theme.of(context).cardColor,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // رقم الحجز والحالة
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${context.tr('booking_number')}: #$bookingId',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Chip(
                  label: Text(
                    statusText,
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: statusColor,
                  avatar: Icon(statusIcon, color: Colors.white, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // اسم الخدمة
            Text(
              '${context.tr('service')}: $serviceName',
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),

            const SizedBox(height: 8),

            // اسم المستخدم
            Row(
              children: [
                Icon(Icons.person_outline,
                    size: 16,
                    color:
                        Theme.of(context).iconTheme.color?.withOpacity(0.6)),
                const SizedBox(width: 4),
                Text(
                  userName,
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color),
                ),
              ],
            ),

            // رقم الهاتف
            if (userPhone.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.phone_outlined,
                      size: 16,
                      color:
                          Theme.of(context).iconTheme.color?.withOpacity(0.6)),
                  const SizedBox(width: 4),
                  Text(
                    userPhone,
                    style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 8),

            // التاريخ والوقت
            Row(
              children: [
                Icon(Icons.calendar_today_outlined,
                    size: 16,
                    color:
                        Theme.of(context).iconTheme.color?.withOpacity(0.6)),
                const SizedBox(width: 4),
                Text(
                  '${context.tr('date')}: $bookingDate',
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time,
                    size: 16,
                    color:
                        Theme.of(context).iconTheme.color?.withOpacity(0.6)),
                const SizedBox(width: 4),
                Text(
                  '${context.tr('time')}: $bookingTime',
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color),
                ),
              ],
            ),

            // الملاحظات
            if (notes != null && notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.note_outlined,
                      size: 16,
                      color:
                          Theme.of(context).iconTheme.color?.withOpacity(0.6)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${context.tr('notes')}: $notes',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],

            // زر الإلغاء للحجوزات المؤكدة فقط
            if (status.toLowerCase() == 'confirmed') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    // TODO: Implement booking cancellation
                  },
                  child: Text(context.tr('cancel_booking')),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
