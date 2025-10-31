import 'package:flutter/material.dart';

void main() {
  runApp(TodoApp());
}

class TodoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: TodoScreen(),
    );
  }
}

class TodoScreen extends StatefulWidget {
  @override
  _TodoScreenState createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  // Lista để lưu trữ các task
  List<TodoItem> _todoItems = [];
  
  // Controller cho TextField
  final TextEditingController _textController = TextEditingController();
  
  // Focus node cho TextField
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Thêm một số task mẫu
    _addSampleTodos();
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // Thêm task mẫu
  void _addSampleTodos() {
    _todoItems.addAll([
      TodoItem(id: 1, title: 'Học Flutter cơ bản', isCompleted: false),
      TodoItem(id: 2, title: 'Tạo Todo App đầu tiên', isCompleted: true),
      TodoItem(id: 3, title: 'Thực hành StatefulWidget', isCompleted: false),
    ]);
  }

  // Thêm task mới
  void _addTodoItem(String title) {
    if (title.trim().isEmpty) return;
    
    setState(() {
      _todoItems.add(TodoItem(
        id: DateTime.now().millisecondsSinceEpoch,
        title: title.trim(),
        isCompleted: false,
      ));
    });
    
    _textController.clear();
    _focusNode.unfocus();
    
    // Hiển thị thông báo
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã thêm task: $title'),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Toggle trạng thái complete/incomplete
  void _toggleTodoItem(int id) {
    setState(() {
      final index = _todoItems.indexWhere((item) => item.id == id);
      if (index != -1) {
        _todoItems[index].isCompleted = !_todoItems[index].isCompleted;
      }
    });
  }

  // Xóa task
  void _deleteTodoItem(int id) {
    final item = _todoItems.firstWhere((item) => item.id == id);
    
    setState(() {
      _todoItems.removeWhere((item) => item.id == id);
    });

    // Hiển thị SnackBar với undo option
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa: ${item.title}'),
        duration: Duration(seconds: 3),
        backgroundColor: Colors.red,
        action: SnackBarAction(
          label: 'HOÀN TÁC',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              _todoItems.add(item);
              // Sắp xếp lại theo id để giữ thứ tự
              _todoItems.sort((a, b) => a.id.compareTo(b.id));
            });
          },
        ),
      ),
    );
  }

  // Xóa tất cả task đã hoàn thành
  void _clearCompletedTasks() {
    final completedCount = _todoItems.where((item) => item.isCompleted).length;
    
    if (completedCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không có task nào đã hoàn thành'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _todoItems.removeWhere((item) => item.isCompleted);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa $completedCount task hoàn thành'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  // Tính toán thống kê
  int get _totalTasks => _todoItems.length;
  int get _completedTasks => _todoItems.where((item) => item.isCompleted).length;
  int get _pendingTasks => _totalTasks - _completedTasks;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Todo App'),
        elevation: 0,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.clear_all),
            onPressed: _clearCompletedTasks,
            tooltip: 'Xóa task đã hoàn thành',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header với thống kê
          _buildStatsHeader(),
          
          // Input field để thêm task mới
          _buildAddTaskSection(),
          
          // Danh sách task
          Expanded(
            child: _buildTodoList(),
          ),
        ],
      ),
    );
  }

  // Widget hiển thị thống kê
  Widget _buildStatsHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Thống kê công việc',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem('Tổng số', _totalTasks, Colors.white),
              _buildStatItem('Hoàn thành', _completedTasks, Colors.green[100]!),
              _buildStatItem('Còn lại', _pendingTasks, Colors.orange[100]!),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            count.toString(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color == Colors.white ? Colors.blue : Colors.blue[700],
            ),
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // Section để thêm task mới
  Widget _buildAddTaskSection() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: 'Thêm task mới...',
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey[600]),
              ),
              onSubmitted: _addTodoItem,
            ),
          ),
          IconButton(
            icon: Icon(Icons.add_circle, color: Colors.blue),
            onPressed: () => _addTodoItem(_textController.text),
          ),
        ],
      ),
    );
  }

  // Danh sách todo items
  Widget _buildTodoList() {
    if (_todoItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 80,
              color: Colors.grey[400],
            ),
            SizedBox(height: 16),
            Text(
              'Chưa có task nào!',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Thêm task đầu tiên của bạn ở trên',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: _todoItems.length,
      itemBuilder: (context, index) {
        final todo = _todoItems[index];
        return _buildTodoTile(todo);
      },
    );
  }

  // Widget cho từng todo item
  Widget _buildTodoTile(TodoItem todo) {
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Checkbox(
          value: todo.isCompleted,
          onChanged: (_) => _toggleTodoItem(todo.id),
          activeColor: Colors.green,
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            fontSize: 16,
            decoration: todo.isCompleted 
                ? TextDecoration.lineThrough 
                : TextDecoration.none,
            color: todo.isCompleted 
                ? Colors.grey[600] 
                : Colors.black87,
          ),
        ),
        subtitle: Text(
          todo.isCompleted ? 'Đã hoàn thành' : 'Chưa hoàn thành',
          style: TextStyle(
            color: todo.isCompleted ? Colors.green : Colors.orange,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: IconButton(
          icon: Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => _deleteTodoItem(todo.id),
        ),
      ),
    );
  }
}

// Model class cho TodoItem
class TodoItem {
  final int id;
  final String title;
  bool isCompleted;

  TodoItem({
    required this.id,
    required this.title,
    required this.isCompleted,
  });
}