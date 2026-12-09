class Appointment {

  final String id;

  final String lawyerId;

  final String lawyerName;

  final String? lawyerImage;

  final String date;

  final String status;

  Appointment({

    required this.id,

    required this.lawyerId,

    required this.lawyerName,

    required this.lawyerImage,

    required this.date,

    required this.status,
  });

  factory Appointment.fromMap(
    Map<String, dynamic> map,
  ) {

    return Appointment(

      id: map['id'],

      lawyerId:
          map['lawyer_id'],

      lawyerName:
          map['lawyer_name'],

      lawyerImage:
          map['lawyer_image'],

      date:
          map['appointment_date'],

      status:
          map['status'] ??
              'pending',
    );
  }
}