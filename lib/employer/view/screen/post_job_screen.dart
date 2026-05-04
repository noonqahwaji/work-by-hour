import 'package:flutter/material.dart';
import 'package:work_by_hour/employer/provider/JobController.dart';

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final JobController _controller = JobController();
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleFormSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    bool success = await _controller.submitJob();

    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Job posted successfully!'),
            backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Failed to post. Check server connection.'),
            backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Professional Job'),
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSectionTitle('Basic Information'),
                    _buildTextField(_controller.titleController, 'Job Title',
                        Icons.work_outline),
                    _buildTextField(_controller.locationController,
                        'Location / City', Icons.location_on_outlined),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: _buildJobTypeDropdown()),
                        const SizedBox(width: 15),
                        Expanded(child: _buildExpLevelDropdown()),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildSectionTitle('Financial Details & Description'),
                    _buildTextField(_controller.salaryController,
                        'Expected Salary', Icons.money,
                        isNumber: true),
                    _buildTextField(
                        _controller.descController,
                        'Comprehensive Job Description',
                        Icons.description_outlined,
                        maxLines: 4),
                    const SizedBox(height: 20),
                    _buildSectionTitle(
                        'Requirements & Benefits (One per line)'),
                    _buildTextField(_controller.requirementsController,
                        'Job Requirements...', Icons.list,
                        maxLines: 3),
                    _buildTextField(_controller.benefitsController,
                        'Offered Benefits...', Icons.star_border,
                        maxLines: 3),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _handleFormSubmit,
                      child: const Text('Post Job Now',
                          style: TextStyle(fontSize: 18)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // --- UI Helper Widgets ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title,
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey)),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon,
      {bool isNumber = false, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        validator: (v) => v!.isEmpty ? 'This field is required' : null,
      ),
    );
  }

  Widget _buildJobTypeDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _controller.selectedJobType,
      decoration: InputDecoration(
          labelText: 'Category',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
      items: ['Tech', 'Cleaning', 'Counstruction', 'Delivery']
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) => setState(() => _controller.selectedJobType = v!),
    );
  }

  Widget _buildExpLevelDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _controller.selectedExpLevel,
      decoration: InputDecoration(
          labelText: 'Experience',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
      items: ['entry', 'mid', 'senior']
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) => setState(() => _controller.selectedExpLevel = v!),
    );
  }
}
