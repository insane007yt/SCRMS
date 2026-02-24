<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>SCRMS - Manage Marks</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body class="bg-light">
    <!-- Navigation -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="#">SCRMS</a>
            <div class="navbar-nav ms-auto">
                <a class="nav-link" href="faculty">Dashboard</a>
                <a class="nav-link" href="login?logout=true">Logout</a>
            </div>
        </div>
    </nav>

    <div class="container py-4">
        <!-- Header -->
        <div class="row mb-4">
            <div class="col">
                <h2><i class="bi bi-clipboard-data"></i> Marks Management</h2>
                <p class="text-muted">Create, view, and manage student marks</p>
            </div>
        </div>

        <!-- Add Marks Form -->
        <div class="row mb-4">
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <h5 class="mb-0"><i class="bi bi-plus-circle"></i> Add New Marks</h5>
                    </div>
                    <div class="card-body">
                        <form id="addMarksForm">
                            <div class="mb-3">
                                <label class="form-label">Student</label>
                                <select class="form-select" name="studentId" required>
                                    <option value="">Select Student</option>
                                    <c:forEach items="${students}" var="student">
                                        <option value="${student.id}">${student.name} (${student.department})</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="mb-3">
                                <label class="form-label">Subject</label>
                                <input type="text" class="form-control" name="subject" required 
                                       placeholder="e.g., Mathematics, Physics">
                            </div>
                            <div class="mb-3">
                                <label class="form-label">Marks</label>
                                <input type="number" class="form-control" name="marks" required 
                                       min="0" max="100" placeholder="Enter marks (0-100)">
                            </div>
                            <button type="submit" class="btn btn-primary">
                                <i class="bi bi-check-circle"></i> Add Marks
                            </button>
                        </form>
                    </div>
                </div>
            </div>
            
            <!-- Quick Stats -->
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <h5 class="mb-0"><i class="bi bi-bar-chart"></i> Statistics</h5>
                    </div>
                    <div class="card-body">
                        <div class="row text-center">
                            <div class="col-4">
                                <h4 class="text-primary">${marks.size()}</h4>
                                <small class="text-muted">Total Records</small>
                            </div>
                            <div class="col-4">
                                <h4 class="text-success">${students.size()}</h4>
                                <small class="text-muted">Students</small>
                            </div>
                            <div class="col-4">
                                <h4 class="text-info" id="avgScore">-</h4>
                                <small class="text-muted">Avg Score</small>
                            </div>
                        </div>
                        <hr>
                        <canvas id="marksChart" height="150"></canvas>
                    </div>
                </div>
            </div>
        </div>

        <!-- Marks Table -->
        <div class="card">
            <div class="card-header d-flex justify-content-between align-items-center">
                <h5 class="mb-0"><i class="bi bi-table"></i> All Marks</h5>
                <div>
                    <input type="text" id="searchInput" class="form-control form-control-sm" 
                           placeholder="Search marks..." style="width: 200px;">
                </div>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table class="table table-striped table-hover" id="marksTable">
                        <thead class="table-dark">
                            <tr>
                                <th>Student</th>
                                <th>Subject</th>
                                <th>Marks</th>
                                <th>Grade</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty marks}">
                                    <tr>
                                        <td colspan="5" class="text-center text-muted">
                                            <i class="bi bi-inbox fs-1 d-block mb-2"></i>
                                            No marks records found. Add some marks to get started.
                                        </td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach items="${marks}" var="mark">
                                        <tr>
                                            <td>
                                                <c:forEach items="${students}" var="student">
                                                    <c:if test="${student.id == mark.studentId}">
                                                        <strong>${student.name}</strong><br>
                                                        <small class="text-muted">${student.department}</small>
                                                    </c:if>
                                                </c:forEach>
                                            </td>
                                            <td>
                                                <span class="fw-medium">${mark.subject}</span>
                                            </td>
                                            <td>
                                                <span class="badge fs-6 ${mark.marks >= 80 ? 'bg-success' : mark.marks >= 60 ? 'bg-warning' : 'bg-danger'}">
                                                    ${mark.marks}
                                                </span>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${mark.marks >= 90}">A+</c:when>
                                                    <c:when test="${mark.marks >= 80}">A</c:when>
                                                    <c:when test="${mark.marks >= 70}">B</c:when>
                                                    <c:when test="${mark.marks >= 60}">C</c:when>
                                                    <c:otherwise>F</c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <button class="btn btn-sm btn-outline-primary" 
                                                        onclick="editMarks(${mark.id}, '${mark.subject}', ${mark.marks})">
                                                    <i class="bi bi-pencil"></i>
                                                </button>
                                                <button class="btn btn-sm btn-outline-danger" 
                                                        onclick="deleteMarks(${mark.id})">
                                                    <i class="bi bi-trash"></i>
                                                </button>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <!-- Edit Modal -->
    <div class="modal fade" id="editModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">Edit Marks</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <form id="editMarksForm">
                        <input type="hidden" id="editId" name="id">
                        <div class="mb-3">
                            <label class="form-label">Subject</label>
                            <input type="text" class="form-control" id="editSubject" name="subject" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Marks</label>
                            <input type="number" class="form-control" id="editMarks" name="marks" required min="0" max="100">
                        </div>
                    </form>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="btn btn-primary" onclick="updateMarks()">Update</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Toast for notifications -->
    <div class="toast-container position-fixed bottom-0 end-0 p-3">
        <div id="notificationToast" class="toast" role="alert">
            <div class="toast-header">
                <strong class="me-auto">SCRMS</strong>
                <button type="button" class="btn-close" data-bs-dismiss="toast"></button>
            </div>
            <div class="toast-body" id="toastMessage">
                Message here
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        // Initialize chart
        let marksData = [];
        <c:forEach items="${marks}" var="mark">
            marksData.push({
                subject: '${mark.subject}',
                marks: ${mark.marks}
            });
        </c:forEach>
        
        // Calculate average
        if (marksData.length > 0) {
            let avg = marksData.reduce((sum, item) => sum + item.marks, 0) / marksData.length;
            document.getElementById('avgScore').textContent = avg.toFixed(1);
        }
        
        // Create subject-wise average chart
        const subjectAverages = {};
        marksData.forEach(item => {
            if (!subjectAverages[item.subject]) {
                subjectAverages[item.subject] = { total: 0, count: 0 };
            }
            subjectAverages[item.subject].total += item.marks;
            subjectAverages[item.subject].count++;
        });
        
        const subjects = Object.keys(subjectAverages);
        const averages = subjects.map(subject => 
            subjectAverages[subject].total / subjectAverages[subject].count
        );
        
        if (subjects.length > 0) {
            const ctx = document.getElementById('marksChart');
            new Chart(ctx, {
                type: 'bar',
                data: {
                    labels: subjects,
                    datasets: [{
                        label: 'Average Marks',
                        data: averages,
                        backgroundColor: 'rgba(13, 110, 253, 0.8)',
                        borderColor: 'rgba(13, 110, 253, 1)',
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    scales: {
                        y: {
                            beginAtZero: true,
                            max: 100
                        }
                    }
                }
            });
        }
        
        // Form submission
        document.getElementById('addMarksForm').onsubmit = function(e) {
            e.preventDefault();
            const formData = new FormData(this);
            formData.append('action', 'create');
            
            fetch('marks', {
                method: 'POST',
                body: formData
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    showToast('Marks added successfully!', 'success');
                    setTimeout(() => location.reload(), 1500);
                } else {
                    showToast('Error: ' + data.error, 'error');
                }
            })
            .catch(error => {
                showToast('Error: ' + error.message, 'error');
            });
        };
        
        // Search functionality
        document.getElementById('searchInput').oninput = function() {
            const filter = this.value.toLowerCase();
            const rows = document.querySelectorAll('#marksTable tbody tr');
            
            rows.forEach(row => {
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(filter) ? '' : 'none';
            });
        };
        
        // Edit functionality
        function editMarks(id, subject, marks) {
            document.getElementById('editId').value = id;
            document.getElementById('editSubject').value = subject;
            document.getElementById('editMarks').value = marks;
            new bootstrap.Modal(document.getElementById('editModal')).show();
        }
        
        function updateMarks() {
            const formData = new FormData(document.getElementById('editMarksForm'));
            formData.append('action', 'update');
            
            fetch('marks', {
                method: 'POST',
                body: formData
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    showToast('Marks updated successfully!', 'success');
                    bootstrap.Modal.getInstance(document.getElementById('editModal')).hide();
                    setTimeout(() => location.reload(), 1500);
                } else {
                    showToast('Error: ' + data.error, 'error');
                }
            })
            .catch(error => {
                showToast('Error: ' + error.message, 'error');
            });
        }
        
        // Delete functionality
        function deleteMarks(id) {
            if (confirm('Are you sure you want to delete this marks record?')) {
                const formData = new FormData();
                formData.append('action', 'delete');
                formData.append('id', id);
                
                fetch('marks', {
                    method: 'POST',
                    body: formData
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        showToast('Marks deleted successfully!', 'success');
                        setTimeout(() => location.reload(), 1500);
                    } else {
                        showToast('Error: ' + data.error, 'error');
                    }
                })
                .catch(error => {
                    showToast('Error: ' + error.message, 'error');
                });
            }
        }
        
        // Toast notification
        function showToast(message, type) {
            const toast = document.getElementById('notificationToast');
            const toastMessage = document.getElementById('toastMessage');
            
            toastMessage.textContent = message;
            toast.className = 'toast ' + (type === 'success' ? 'bg-success text-white' : 'bg-danger text-white');
            
            new bootstrap.Toast(toast).show();
        }
    </script>
</body>
</html>