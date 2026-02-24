<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>SCRMS - Faculty Dashboard</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link href="../css/modern.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/apexcharts"></script>
    <style>
        /* Hide legacy side navigation in top-tab layout */
        .side-nav { display:none !important; }
        .main-content { margin-left:0; padding: 2rem; min-height:100vh; background: var(--background-light); }
        .topbar {
            background: #fff;
            border-bottom: 1px solid rgba(0,0,0,0.06);
        }
        .tab-pill {
            background: rgba(13,110,253,0.06);
            border-radius: 9999px;
            padding: .35rem .75rem;
        }
        .action-card { border-radius: 1rem; padding: 1.5rem; }
        .stats-list .item { padding: 1rem; border-bottom: 1px solid rgba(0,0,0,0.06); }
        @media (max-width: 768px) { .main-content{ padding: 1rem; } }
    </style>
</head>
<body>
    <!-- Top Bar with Tabs -->
    <div class="topbar">
        <div class="container-fluid py-3">
            <div class="d-flex align-items-center justify-content-between">
                <div class="d-flex align-items-center gap-3">
                    <div class="d-flex align-items-center">
                        <i class="bi bi-mortarboard-fill fs-4 text-primary me-2"></i>
                        <div>
                            <div class="fw-semibold">SCRMS</div>
                            <small class="text-muted">Faculty Portal</small>
                        </div>
                    </div>
                    <ul class="nav nav-pills ms-3">
                        <li class="nav-item"><a class="nav-link active tab-pill" data-bs-toggle="tab" href="#overview">Overview</a></li>
                        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="#attendance">Attendance</a></li>
                        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="#marks">Marks</a></li>
                        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="#resources">Resources</a></li>
                        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="#maintenance">Maintenance</a></li>
                        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="#schedule">Schedule</a></li>
                    </ul>
                </div>
                <div class="d-flex align-items-center gap-3">
                    <div class="text-end d-none d-md-block">
                        <div class="fw-semibold">${faculty.name}</div>
                        <small class="text-muted">${faculty.department}</small>
                    </div>
                    <a href="${pageContext.request.contextPath}/login?logout=true" class="btn btn-outline-secondary btn-sm"><i class="bi bi-box-arrow-right me-1"></i>Logout</a>
                </div>
            </div>
        </div>
    </div>

    <div class="main-content">
        <div class="tab-content">
            <div class="tab-pane fade show active" id="overview">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h4>Faculty Dashboard</h4>
                    <button class="btn btn-primary d-md-none" id="toggleNav"><i class="bi bi-list"></i></button>
                </div>

                <div class="row g-4 mb-4">
                    <div class="col-md-3">
                        <div class="action-card bg-white shadow-sm">
                            <h6 class="mb-2">Total Students</h6>
                            <h3>45</h3>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="action-card bg-white shadow-sm">
                            <h6 class="mb-2">Avg Attendance</h6>
                            <h3>87%</h3>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="action-card bg-white shadow-sm">
                            <h6 class="mb-2">Pending Tasks</h6>
                            <h3>3</h3>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="action-card bg-white shadow-sm prediction-card">
                            <h6 class="mb-2 text-white">Class Success</h6>
                            <h3 class="text-white">78%</h3>
                        </div>
                    </div>
                </div>

                <div class="row g-4">
                    <div class="col-md-8">
                        <div class="card h-100">
                            <div class="card-body">
                                <h5>Class Performance</h5>
                                <canvas id="performanceChart" height="280"></canvas>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card h-100">
                            <div class="card-body">
                                <h5>Quick Stats</h5>
                                <div class="stats-list mt-3">
                                    <div class="item d-flex justify-content-between align-items-center">
                                        <div>
                                            <small class="text-muted">Assignments Due</small>
                                            <h6 class="mb-0">2</h6>
                                        </div>
                                        <i class="bi bi-journal-text fs-3 text-muted"></i>
                                    </div>
                                    <div class="item d-flex justify-content-between align-items-center">
                                        <div>
                                            <small class="text-muted">Upcoming Sessions</small>
                                            <h6 class="mb-0">1</h6>
                                        </div>
                                        <i class="bi bi-calendar-event fs-3 text-muted"></i>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-pane fade" id="schedule">
                <h4>My Teaching Schedule</h4>
                <div class="card mt-3">
                    <div class="card-body">
                        <div class="table-responsive">
                            <table class="table table-striped">
                                <thead><tr><th>Day</th><th>Time</th><th>Class</th><th>Subject</th><th>Room</th></tr></thead>
                                <tbody>
                                    <tr><td>Monday</td><td>9:00-10:00</td><td>CSE-3A</td><td>Data Structures</td><td>Lab 1</td></tr>
                                    <tr><td>Monday</td><td>11:00-12:00</td><td>CSE-3B</td><td>Database Systems</td><td>Room 301</td></tr>
                                    <tr><td>Tuesday</td><td>10:00-11:00</td><td>CSE-4A</td><td>Web Technologies</td><td>Lab 2</td></tr>
                                    <tr><td>Wednesday</td><td>9:00-10:00</td><td>CSE-3A</td><td>Data Structures</td><td>Lab 1</td></tr>
                                    <tr><td>Thursday</td><td>11:00-12:00</td><td>CSE-3B</td><td>Database Systems</td><td>Room 301</td></tr>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-pane fade" id="resources">
                <h4>Upload Study Material</h4>
                <div class="card mt-3">
                    <div class="card-body">
                        <form class="vstack gap-3">
                            <div>
                                <label class="form-label">Resource Title</label>
                                <input class="form-control" placeholder="e.g., Module 3 - Trees and Graphs" />
                            </div>
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <label class="form-label">Select Class</label>
                                    <select class="form-select">
                                        <option>CSE-3A - Data Structures</option>
                                        <option>CSE-3B - Database Systems</option>
                                        <option>CSE-4A - Web Technologies</option>
                                    </select>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Resource Type</label>
                                    <select class="form-select">
                                        <option>Lecture Notes</option>
                                        <option>Assignment</option>
                                        <option>Lab Manual</option>
                                        <option>Reference Material</option>
                                    </select>
                                </div>
                            </div>
                            <div>
                                <label class="form-label">Description</label>
                                <textarea class="form-control" rows="3" placeholder="Brief description of the resource..."></textarea>
                            </div>
                            <div>
                                <label class="form-label">Upload File</label>
                                <input type="file" class="form-control" accept=".pdf,.doc,.docx,.ppt,.pptx" />
                            </div>
                            <div class="d-grid">
                                <button type="button" class="btn btn-primary"><i class="bi bi-upload me-2"></i>Upload Resource</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>

            <div class="tab-pane fade" id="maintenance">
                <h4>Report Maintenance Issue</h4>
                <div class="row g-4 mt-1">
                    <div class="col-lg-6">
                        <div class="card">
                            <div class="card-body">
                                <form class="vstack gap-3">
                                    <div>
                                        <label class="form-label">Lab/Room</label>
                                        <select class="form-select">
                                            <option>Computer Lab 1</option>
                                            <option>Computer Lab 2</option>
                                            <option>Network Lab</option>
                                            <option>IoT Lab</option>
                                        </select>
                                    </div>
                                    <div>
                                        <label class="form-label">Issue Type</label>
                                        <select class="form-select">
                                            <option>Hardware Issue</option>
                                            <option>Software Issue</option>
                                            <option>Electrical Issue</option>
                                            <option>Other</option>
                                        </select>
                                    </div>
                                    <div>
                                        <label class="form-label">Description</label>
                                        <textarea class="form-control" rows="4" placeholder="Describe the issue in detail..."></textarea>
                                    </div>
                                    <div>
                                        <label class="form-label">Priority</label>
                                        <select class="form-select">
                                            <option>Low</option>
                                            <option>Medium</option>
                                            <option>High</option>
                                            <option>Urgent</option>
                                        </select>
                                    </div>
                                    <div class="d-grid">
                                        <button type="button" class="btn btn-warning"><i class="bi bi-exclamation-triangle me-2"></i>Submit Request</button>
                                    </div>
                                </form>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-6">
                        <div class="card h-100">
                            <div class="card-body">
                                <h6 class="mb-3">My Maintenance Requests</h6>
                                <div class="table-responsive">
                                    <table class="table">
                                        <thead><tr><th>Lab</th><th>Issue</th><th>Status</th><th>Date</th></tr></thead>
                                        <tbody>
                                            <tr><td>Computer Lab 1</td><td>AC not working</td><td><span class="badge bg-secondary">Pending</span></td><td>2025-10-20</td></tr>
                                            <tr><td>Network Lab</td><td>5 PCs need repair</td><td><span class="badge bg-info">In Progress</span></td><td>2025-10-18</td></tr>
                                            <tr><td>Computer Lab 2</td><td>Projector malfunction</td><td><span class="badge bg-success">Resolved</span></td><td>2025-10-15</td></tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-pane fade" id="attendance">
                <h4>Upload Attendance</h4>
                <div class="card mt-3">
                    <div class="card-body">
                        <div class="row g-3 mb-3">
                            <div class="col-md-6">
                                <label class="form-label">Select Class</label>
                                <select class="form-select" id="attClass">
                                    <option value="1">CSE-3A - Data Structures</option>
                                    <option value="2">CSE-3B - Database Systems</option>
                                    <option value="3">CSE-4A - Web Technologies</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Date</label>
                                <input type="date" class="form-control" id="attDate" />
                            </div>
                        </div>
                        <div class="border rounded p-3 mb-3" style="max-height:24rem; overflow:auto;">
                            <table class="table align-middle">
                                <thead><tr><th>Roll No</th><th>Student Name</th><th>Present</th></tr></thead>
                                <tbody>
                                    <tr><td>S001</td><td>Alex Johnson</td><td><input type="checkbox" checked /></td></tr>
                                    <tr><td>S002</td><td>Emily Davis</td><td><input type="checkbox" /></td></tr>
                                    <tr><td>S003</td><td>Michael Brown</td><td><input type="checkbox" checked /></td></tr>
                                    <tr><td>S004</td><td>Sarah Wilson</td><td><input type="checkbox" checked /></td></tr>
                                    <tr><td>S005</td><td>James Miller</td><td><input type="checkbox" /></td></tr>
                                </tbody>
                            </table>
                        </div>
                        <div class="d-grid">
                            <button type="button" class="btn btn-primary"><i class="bi bi-upload me-2"></i>Submit Attendance</button>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-pane fade" id="marks">
                <h4>Upload Marks</h4>
                <div class="card mt-3">
                    <div class="card-body">
                        <div class="row g-3 mb-3">
                            <div class="col-md-4">
                                <label class="form-label">Select Class</label>
                                <select class="form-select">
                                    <option value="1">CSE-3A - Data Structures</option>
                                    <option value="2">CSE-3B - Database Systems</option>
                                    <option value="3">CSE-4A - Web Technologies</option>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Assessment Type</label>
                                <select class="form-select">
                                    <option value="mid1">Mid-Term 1</option>
                                    <option value="mid2">Mid-Term 2</option>
                                    <option value="assignment">Assignment</option>
                                    <option value="final">Final Exam</option>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Max Marks</label>
                                <input type="number" class="form-control" placeholder="100" />
                            </div>
                        </div>
                        <div class="border rounded p-3 mb-3">
                            <p class="text-muted mb-2">Or upload marks via CSV file</p>
                            <input type="file" class="form-control" accept=".csv,.xlsx" />
                        </div>
                        <div class="d-grid">
                            <button type="button" class="btn btn-primary"><i class="bi bi-upload me-2"></i>Upload Marks</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const perfCtx = document.getElementById('performanceChart').getContext('2d');
            new Chart(perfCtx, {
                type: 'bar',
                data: {
                    labels: ['Math', 'Physics', 'CS', 'English'],
                    datasets: [{ data: [85,78,92,88], backgroundColor: ['#6366f1','#22c55e','#2563eb','#f59e0b'] }]
                },
                options: { responsive:true }
            });

            // resource prediction chart
            if (document.getElementById('resourcePredictionChart')) {
                const opts = { series:[{name:'Hours',data:[4,3,2,1]}], chart:{type:'bar',height:200}, xaxis:{categories:['Math','Physics','CS','Eng']} };
                new ApexCharts(document.getElementById('resourcePredictionChart'), opts).render();
            }

            // Fetch maintenance risk using real equipment metrics
            function fetchResourcePrediction(equipmentId = 2) {
                fetch('${pageContext.request.contextPath}/api/equipment/metrics?equipmentId=' + equipmentId)
                    .then(r => {
                        if (!r.ok) throw new Error('equipment metrics fetch failed');
                        return r.json();
                    })
                    .then(metrics => {
                        const params = new URLSearchParams();
                        params.append('action','maintenance');
                        params.append('usageHours', metrics.usageHours || 0);
                        params.append('errorCount', metrics.errorCount || 0);
                        params.append('ageYears', metrics.ageYears || 0);

                        return fetch('${pageContext.request.contextPath}/predict', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body: params.toString() });
                    })
                    .then(r => r.json())
                    .then(data => {
                        if (data && data.risk) {
                            const badge = document.createElement('div');
                            badge.className = 'mt-3';
                            badge.innerHTML = '<strong>Maintenance Risk:</strong> ' + Math.round(data.risk) + '%';
                            const container = document.querySelector('#resourcePredictionChart').parentElement;
                            container.appendChild(badge);
                        }
                    })
                    .catch(console.error);
            }

            fetchResourcePrediction();

            // --- New: Wire lightweight POST APIs ---
            const base = '${pageContext.request.contextPath}';

            // Submit Attendance (prompt-based for demo wiring)
            document.querySelector('#attendance .btn.btn-primary')?.addEventListener('click', async () => {
                const studentId = prompt('Student ID (numeric)'); if (!studentId) return;
                const date = (document.getElementById('attDate')?.value) || new Date().toISOString().slice(0,10);
                const status = prompt("Status (P/A or present/absent)", 'P'); if (!status) return;
                const fd = new URLSearchParams({ studentId, date, status });
                try{
                    const res = await fetch(base + '/api/faculty/attendance', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body: fd.toString(), credentials:'include' });
                    if (!res.ok){ const t = await res.text(); throw new Error('HTTP '+res.status+': '+t); }
                    alert('Attendance saved');
                }catch(e){ alert('Failed to save attendance: ' + (e && e.message ? e.message : e)); }
            });

            // Upload Marks (prompt-based)
            document.querySelector('#marks .btn.btn-primary')?.addEventListener('click', async () => {
                const studentId = prompt('Student ID (numeric)'); if (!studentId) return;
                const subject = prompt('Subject code or name', 'CS101'); if (!subject) return;
                const score = prompt('Score', '85'); if (!score) return;
                const fd = new URLSearchParams({ studentId, subject, score });
                try{
                    const res = await fetch(base + '/api/faculty/marks', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body: fd.toString(), credentials:'include' });
                    if (!res.ok){ const t = await res.text(); throw new Error('HTTP '+res.status+': '+t); }
                    alert('Marks saved');
                }catch(e){ alert('Failed to save marks: ' + (e && e.message ? e.message : e)); }
            });

            // Submit Maintenance Request (prompt-based)
            document.querySelector('#maintenance .btn.btn-warning')?.addEventListener('click', async () => {
                const labId = prompt('Lab ID (numeric, optional)') || '';
                const issue = prompt('Issue/Description'); if (!issue) return;
                const priority = prompt('Priority (Low/Medium/High/Urgent)', 'Medium') || 'Medium';
                const fd = new URLSearchParams({ labId, issue, priority });
                try{
                    const res = await fetch(base + '/api/maintenance/submit', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body: fd.toString(), credentials:'include' });
                    if (!res.ok){ const t = await res.text(); throw new Error('HTTP '+res.status+': '+t); }
                    alert('Maintenance request submitted');
                }catch(e){ alert('Failed to submit request: ' + (e && e.message ? e.message : e)); }
            });

            document.getElementById('toggleNav').addEventListener('click', function(){ document.querySelector('.side-nav').classList.toggle('show'); });
        });
    </script>
</body>
</html>
