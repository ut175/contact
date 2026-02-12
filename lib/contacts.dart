class Contacts {
  String name, phonenumber, email, imageUrl;
  Contacts(
      {required this.name, required this.phonenumber, required this.email,required this.imageUrl});

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phonenumber': phonenumber,
      'email': email,
      
    };
  }

  factory Contacts.formJson(Map<String, dynamic> json) {
    return Contacts(
        name: json['name'],
        phonenumber: json['phonenumber'],
        email: json['email'],
        imageUrl: json['imageUrl']);
  }

  static void fromJson(jsonDecode) {}
}
