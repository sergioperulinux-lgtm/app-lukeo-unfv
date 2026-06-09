import '../repositories/user_repository.dart';

class SaveStudentDataUsecase {
  final UserRepository repository;
  SaveStudentDataUsecase(this.repository);
  Future<void> call({required String studentCode, required String dni, required String anexo}) => repository.saveStudentData(studentCode: studentCode, dni: dni, anexo: anexo);
}
