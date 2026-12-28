class ProjectModel {
  final String id;
  final String namaProyek;
  final String deadline;
  final String statusPengerjaan;
  final String demoUrl;

  const ProjectModel({
    required this.id,
    required this.namaProyek,
    required this.deadline,
    required this.statusPengerjaan,
    required this.demoUrl,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: (json['id'] ?? '').toString(),
      namaProyek: (json['namaProyek'] ?? 'Proyek').toString(),
      deadline: (json['deadline'] ?? '').toString(),
      statusPengerjaan: (json['statusPengerjaan'] ?? '').toString(),
      demoUrl: (json['demoUrl'] ?? '').toString(),
    );
  }
}

class ChecklistItemModel {
  final String id;
  final String text;
  final bool done;

  const ChecklistItemModel({
    required this.id,
    required this.text,
    required this.done,
  });

  factory ChecklistItemModel.fromJson(Map<String, dynamic> json) {
    return ChecklistItemModel(
      id: (json['id'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
      done: json['done'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'done': done,
      };

  ChecklistItemModel copyWith({bool? done, String? text}) {
    return ChecklistItemModel(
      id: id,
      text: text ?? this.text,
      done: done ?? this.done,
    );
  }
}

class TaskMemberModel {
  final String id;
  final String nama;
  final String avatarUrl;
  final String roleTitle;

  const TaskMemberModel({
    required this.id,
    required this.nama,
    required this.avatarUrl,
    required this.roleTitle,
  });

  factory TaskMemberModel.fromJson(Map<String, dynamic> json) {
    return TaskMemberModel(
      id: (json['id'] ?? '').toString(),
      nama: (json['nama'] ?? '').toString(),
      avatarUrl: (json['avatarUrl'] ?? '').toString(),
      roleTitle: (json['roleTitle'] ?? '').toString(),
    );
  }
}

class TaskCardModel {
  final String id;
  final String projectId;
  final String projectName;
  final String judul;
  final String catatan;
  final String column; // todo | doing | done
  final String priority;
  final String priorityLabel; // High | Medium | Low
  final String tag;
  final String? dueDate;
  final String createdAt;
  final int checklistTotal;
  final int checklistDone;
  final List<ChecklistItemModel> checklist;
  final List<TaskMemberModel> members;

  const TaskCardModel({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.judul,
    required this.catatan,
    required this.column,
    required this.priority,
    required this.priorityLabel,
    required this.tag,
    required this.dueDate,
    required this.createdAt,
    required this.checklistTotal,
    required this.checklistDone,
    required this.checklist,
    required this.members,
  });

  factory TaskCardModel.fromJson(Map<String, dynamic> json) {
    final rawChecklist = (json['checklist'] as List<dynamic>?) ?? const [];
    final rawMembers = (json['members'] as List<dynamic>?) ?? const [];

    return TaskCardModel(
      id: (json['id'] ?? '').toString(),
      projectId: (json['projectId'] ?? '').toString(),
      projectName: (json['projectName'] ?? '').toString(),
      judul: (json['judul'] ?? '').toString(),
      catatan: (json['catatan'] ?? '').toString(),
      column: (json['column'] ?? 'todo').toString().toLowerCase(),
      priority: (json['priority'] ?? 'Sedang').toString(),
      priorityLabel: (json['priorityLabel'] ?? 'Medium').toString(),
      tag: (json['tag'] ?? 'Fitur').toString(),
      dueDate: json['dueDate']?.toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
      checklistTotal: _asInt(json['checklistTotal']),
      checklistDone: _asInt(json['checklistDone']),
      checklist: rawChecklist
          .whereType<Map<String, dynamic>>()
          .map(ChecklistItemModel.fromJson)
          .toList(),
      members: rawMembers
          .whereType<Map<String, dynamic>>()
          .map(TaskMemberModel.fromJson)
          .toList(),
    );
  }
}

class TasksBoardData {
  final List<ProjectModel> projects;
  final List<TaskCardModel> todo;
  final List<TaskCardModel> doing;
  final List<TaskCardModel> done;
  final int totalCards;

  const TasksBoardData({
    required this.projects,
    required this.todo,
    required this.doing,
    required this.done,
    required this.totalCards,
  });

  factory TasksBoardData.fromJson(Map<String, dynamic> json) {
    final rawProjects = (json['projects'] as List<dynamic>?) ?? const [];
    final columns = (json['columns'] as Map<String, dynamic>?) ?? const {};

    List<TaskCardModel> parseCol(String key) {
      final list = (columns[key] as List<dynamic>?) ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(TaskCardModel.fromJson)
          .toList();
    }

    return TasksBoardData(
      projects: rawProjects
          .whereType<Map<String, dynamic>>()
          .map(ProjectModel.fromJson)
          .toList(),
      todo: parseCol('todo'),
      doing: parseCol('doing'),
      done: parseCol('done'),
      totalCards: _asInt(json['totalCards']),
    );
  }
}

class NotificationItemModel {
  final String id;
  final String type;
  final String title;
  final String message;
  final String createdAt;
  final String priority;

  const NotificationItemModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.priority,
  });

  factory NotificationItemModel.fromJson(Map<String, dynamic> json) {
    return NotificationItemModel(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? 'INFO').toString(),
      title: (json['title'] ?? 'Notifikasi').toString(),
      message: (json['message'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
      priority: (json['priority'] ?? 'normal').toString().toLowerCase(),
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
