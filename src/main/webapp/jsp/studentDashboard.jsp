<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>SCRMS - Student Dashboard</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link href="../css/modern.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/apexcharts"></script>
    <style>
        /* Hide legacy layout to show modern tabbed UI */
        .side-nav, .main-content { display: none !important; }
        .side-nav {
            width: 280px;
            position: fixed;
            left: 0;
            top: 0;
            bottom: 0;
            background: white;
            border-right: 1px solid rgba(0,0,0,0.1);
            z-index: 1000;
            transition: all 0.3s ease;
        }
        .main-content {
            margin-left: 280px;
            transition: all 0.3s ease;
            padding: 2rem;
            min-height: 100vh;
            background: var(--background-light);
        }
        .prediction-card {
            background: linear-gradient(135deg, #6366f1 0%, #8b5cf6 100%);
            color: white;
        }
        .nav-link {
            border-radius: 0.5rem;
            margin: 0.25rem 1rem;
            padding: 0.75rem 1rem;
            color: var(--text-dark);
            display: flex;
            align-items: center;
            transition: all 0.3s ease;
        }
        .nav-link:hover {
            background: var(--background-light);
            color: var(--primary-color);
        }
        .nav-link.active {
            background: var(--primary-color);
            color: white;
        }
        .nav-link i {
            margin-right: 0.75rem;
            font-size: 1.25rem;
        }
        .performance-indicator {
            position: relative;
            padding: 1.5rem;
            background: white;
            border-radius: 1rem;
            overflow: hidden;
        }
        .performance-indicator::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            width: 100%;
            height: 4px;
            background: linear-gradient(90deg, var(--danger-color) 0%, var(--warning-color) 50%, var(--success-color) 100%);
        }
        .ai-prediction {
            position: relative;
            overflow: hidden;
        }
        .ai-prediction::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, transparent 60%);
            animation: pulse 4s linear infinite;
        }
        @keyframes pulse {
            0% { transform: scale(1); opacity: 0.5; }
            50% { transform: scale(1.2); opacity: 0.2; }
            100% { transform: scale(1); opacity: 0.5; }
        }
        @media (max-width: 768px) {
            .side-nav {
                transform: translateX(-100%);
            }
            .main-content {
                margin-left: 0;
            }
            .side-nav.show {
                transform: translateX(0);
            }
        }
    </style>
</head>
<body>
    <!-- Modern Student Dashboard (Tabbed UI) -->
    <div class="min-vh-100" style="background: linear-gradient(135deg,#eff6ff,#ecfdf5);">
      <div class="container py-4">
        <!-- Header -->
        <div class="d-flex align-items-center justify-content-between mb-4">
          <div class="d-flex align-items-center gap-3">
            <div class="rounded-3 p-2" style="background: linear-gradient(135deg,#2563eb,#16a34a);"><i class="bi bi-mortarboard-fill text-white"></i></div>
            <div>
              <h5 class="mb-0 text-primary">SCRMS</h5>
              <small class="text-muted">Student Portal</small>
            </div>
          </div>
          <div class="d-flex align-items-center gap-3">
            <div class="text-end d-none d-sm-block">
              <div class="fw-semibold">${student.name}</div>
              <small class="text-muted">${student.department}</small>
            </div>
            <a href="${pageContext.request.contextPath}/login?logout=true" class="btn btn-outline-secondary btn-sm"><i class="bi bi-box-arrow-right me-1"></i>Logout</a>
          </div>
        </div>

        <!-- Tabs -->
        <ul class="nav nav-pills nav-fill mb-3" role="tablist">
          <li class="nav-item"><button class="nav-link active" data-bs-toggle="tab" data-bs-target="#s-overview" type="button">Overview</button></li>
          <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#s-attendance" type="button">Attendance</button></li>
          <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#s-marks" type="button">Marks</button></li>
          <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#s-resources" type="button">Resources</button></li>
          <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#s-labs" type="button">Labs</button></li>
          <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#s-timetable" type="button">Timetable</button></li>
        </ul>

        <div class="tab-content">
          <!-- Overview -->
          <div class="tab-pane fade show active" id="s-overview">
            <div class="row g-3 mb-3">
              <div class="col-md-3">
                <div class="card border-0" style="background: linear-gradient(135deg,#eff6ff,#dbeafe)">
                  <div class="card-body">
                    <div class="text-muted small">Average Attendance</div>
                    <div class="h4 text-primary" id="kpi_att_pct">--%</div>
                    <div class="progress" style="height:6px"><div id="kpi_att_bar" class="progress-bar bg-primary" style="width:0%"></div></div>
                  </div>
                </div>
              </div>
              <div class="col-md-3">
                <div class="card border-0" style="background: linear-gradient(135deg,#ecfdf5,#d1fae5)">
                  <div class="card-body">
                    <div class="text-muted small">Average Marks</div>
                    <div class="h4 text-success" id="kpi_marks_pct">--%</div>
                    <div class="progress" style="height:6px"><div id="kpi_marks_bar" class="progress-bar bg-success" style="width:0%"></div></div>
                  </div>
                </div>
              </div>
              <div class="col-md-3">
                <div class="card border-0" style="background: #f3e8ff">
                  <div class="card-body">
                    <div class="text-muted small">Subjects Enrolled</div>
                    <div class="h4 text-purple">5</div>
                  </div>
                </div>
              </div>
              <div class="col-md-3">
                <div class="card border-0" style="background: #ffedd5">
                  <div class="card-body">
                    <div class="text-muted small">Pending Assignments</div>
                    <div class="h4 text-warning">3</div>
                  </div>
                </div>
              </div>
            </div>

            <!-- Sustainability Metrics -->
            <div class="card mt-3" style="background: linear-gradient(90deg,#dcfce7,#ecfeff)">
              <div class="card-body">
                <div class="d-flex align-items-center gap-3 mb-3">
                  <div class="rounded p-2 bg-success text-white"><i class="bi bi-leaf"></i></div>
                  <div>
                    <h6 class="mb-0 text-success">Sustainability Dashboard</h6>
                    <small class="text-muted">Your environmental impact and optimization insights</small>
                  </div>
                </div>
                <div class="row g-3">
                  <div class="col-md-2 col-6"><div class="p-3 bg-white rounded border h-100"><div class="small text-muted">Energy Saved</div><div class="h5 mb-0 text-success">234 kWh</div><div class="progress mt-2" style="height:6px"><div class="progress-bar bg-success" style="width:75%"></div></div></div></div>
                  <div class="col-md-2 col-6"><div class="p-3 bg-white rounded border h-100"><div class="small text-muted">Paperless Docs</div><div class="h5 mb-0 text-primary">89</div><div class="progress mt-2" style="height:6px"><div class="progress-bar bg-primary" style="width:85%"></div></div></div></div>
                  <div class="col-md-2 col-6"><div class="p-3 bg-white rounded border h-100"><div class="small text-muted">Carbon Reduced</div><div class="h5 mb-0 text-success">156 kg</div><div class="progress mt-2" style="height:6px"><div class="progress-bar bg-success" style="width:68%"></div></div></div></div>
                  <div class="col-md-2 col-6"><div class="p-3 bg-white rounded border h-100"><div class="small text-muted">Water Saved</div><div class="h5 mb-0 text-info">450 L</div><div class="progress mt-2" style="height:6px"><div class="progress-bar bg-info" style="width:60%"></div></div></div></div>
                  <div class="col-md-2 col-6"><div class="p-3 bg-white rounded border h-100"><div class="small text-muted">Recycling Rate</div><div class="h5 mb-0 text-warning">78%</div><div class="progress mt-2" style="height:6px"><div class="progress-bar bg-warning" style="width:78%"></div></div></div></div>
                  <div class="col-md-2 col-6"><div class="p-3 bg-white rounded border h-100"><div class="small text-muted">Green Score</div><div class="h5 mb-0 text-success">85/100</div></div></div>
                </div>

                <div class="row g-3 mt-1">
                  <div class="col-lg-6"><div class="bg-white rounded border p-3 h-100"><h6>Daily Energy Consumption</h6><canvas id="s_energy_chart" height="220"></canvas></div></div>
                  <div class="col-lg-6"><div class="bg-white rounded border p-3 h-100"><h6>Monthly Impact Trends</h6><canvas id="s_monthly_chart" height="220"></canvas></div></div>
                </div>

                <div class="row g-3 mt-1">
                  <div class="col-md-6">
                    <div class="p-3 bg-white rounded border h-100">
                      <h6 class="mb-2">Active Practices</h6>
                      <ul class="mb-0 text-muted">
                        <li>100% digital assignment submission</li>
                        <li>Automated lighting in labs</li>
                        <li>Energy-efficient equipment prioritized</li>
                        <li>Smart cooling optimization</li>
                      </ul>
                    </div>
                  </div>
                  <div class="col-md-6">
                    <div class="p-3 bg-white rounded border h-100">
                      <h6 class="mb-2">Recommendations</h6>
                      <ul class="mb-0 text-muted">
                        <li>Schedule classes during optimal hours</li>
                        <li>Use digital resources instead of prints</li>
                        <li>Turn off equipment when not in use</li>
                        <li>Participate in campus green initiatives</li>
                      </ul>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <div class="row g-3 mb-3">
              <div class="col-lg-6">
                <div class="card h-100"><div class="card-body"><h6>Attendance Overview</h6><canvas id="s_attendance_chart" height="220"></canvas></div></div>
              </div>
              <div class="col-lg-6">
                <div class="card h-100"><div class="card-body"><h6>Performance Trends</h6><canvas id="s_performance_chart" height="220"></canvas></div></div>
              </div>
            </div>

            <div class="card" style="background:#ecfdf5">
              <div class="card-body">
                <h6 class="mb-3"><i class="bi bi-robot me-2"></i>AI Performance Prediction</h6>
                <div class="row g-3">
                  <div class="col-12 d-flex justify-content-end">
                    <span id="s_risk_badge" class="badge bg-success">On Track</span>
                  </div>
                  <div class="col-md-4"><div class="p-3 bg-white rounded border"><div class="small text-muted">Predicted Grade</div><div id="s_pred_grade" class="display-6">--</div><div class="text-muted small">Based on current performance</div></div></div>
                  <div class="col-md-4"><div class="p-3 bg-white rounded border"><div class="small text-muted">Confidence Score</div><div id="s_conf" class="h4 mb-1">--%</div><div class="progress" style="height:6px"><div id="s_conf_bar" class="progress-bar bg-info" style="width:0%"></div></div></div></div>
                  <div class="col-md-4"><div class="p-3 bg-white rounded border"><div class="small text-muted">Pass Probability</div><div id="s_pass" class="h4 mb-1">--%</div><div class="progress" style="height:6px"><div id="s_pass_bar" class="progress-bar bg-success" style="width:0%"></div></div></div></div>
                </div>
                <div class="mt-3 p-3 bg-white rounded border">
                  <h6 class="mb-2"><i class="bi bi-cpu me-2"></i>AI Recommendations</h6>
                  <ul id="s_recs" class="mb-0"></ul>
                </div>
              </div>
            </div>
          </div>

          <!-- Attendance -->
          <div class="tab-pane fade" id="s-attendance">
            <div class="card"><div class="card-body">
              <h6 class="mb-3">Attendance Record</h6>
              <div class="table-responsive">
                <table class="table align-middle">
                  <thead><tr><th>Subject</th><th>Attended</th><th>Total</th><th>Percentage</th><th>Status</th></tr></thead>
                  <tbody id="s_att_table">
                    <tr><td>Data Structures</td><td>42</td><td>45</td><td><div class="d-flex align-items-center gap-2"><div class="progress w-25" style="height:6px"><div class="progress-bar" style="width:93%"></div></div><span>93%</span></div></td><td><span class="badge bg-success">Good</span></td></tr>
                    <tr><td>Database Systems</td><td>38</td><td>45</td><td><div class="d-flex align-items-center gap-2"><div class="progress w-25" style="height:6px"><div class="progress-bar bg-warning" style="width:84%"></div></div><span>84%</span></div></td><td><span class="badge bg-secondary">Warning</span></td></tr>
                  </tbody>
                </table>
              </div>
            </div></div>
          </div>

          <!-- Marks -->
          <div class="tab-pane fade" id="s-marks">
            <div class="card"><div class="card-body">
              <h6 class="mb-3">Academic Performance</h6>
              <div class="table-responsive">
                <table class="table align-middle">
                  <thead><tr><th>Subject</th><th>Mid 1</th><th>Mid 2</th><th>Assignments</th><th>Overall</th><th>Grade</th></tr></thead>
                  <tbody>
                    <tr><td>Data Structures</td><td>85</td><td>90</td><td>95</td><td><div class="d-flex align-items-center gap-2"><div class="progress w-25" style="height:6px"><div class="progress-bar bg-success" style="width:90%"></div></div><span>90%</span></div></td><td><span class="badge bg-primary">A+</span></td></tr>
                    <tr><td>Database Systems</td><td>78</td><td>82</td><td>88</td><td><div class="d-flex align-items-center gap-2"><div class="progress w-25" style="height:6px"><div class="progress-bar bg-info" style="width:83%"></div></div><span>83%</span></div></td><td><span class="badge bg-info">A</span></td></tr>
                  </tbody>
                </table>
              </div>
            </div></div>
          </div>

          <!-- Resources -->
          <div class="tab-pane fade" id="s-resources">
            <div class="card"><div class="card-body">
              <h6 class="mb-3">Study Resources</h6>
              <div class="vstack gap-2">
                <div class="d-flex align-items-center justify-content-between p-3 border rounded">
                  <div class="d-flex align-items-center gap-3"><div class="bg-primary-subtle p-2 rounded"><i class="bi bi-book text-primary"></i></div><div><div>Data Structures - Module 3 Notes</div><small class="text-muted">PDF • 2.4 MB • 2025-10-15</small></div></div>
                  <button class="btn btn-outline-secondary btn-sm"><i class="bi bi-download me-1"></i>Download</button>
                </div>
                <div class="d-flex align-items-center justify-content-between p-3 border rounded">
                  <div class="d-flex align-items-center gap-3"><div class="bg-primary-subtle p-2 rounded"><i class="bi bi-book text-primary"></i></div><div><div>DBMS Assignment 2</div><small class="text-muted">PDF • 1.1 MB • 2025-10-18</small></div></div>
                  <button class="btn btn-outline-secondary btn-sm"><i class="bi bi-download me-1"></i>Download</button>
                </div>
              </div>
            </div></div>
          </div>

          <!-- Labs -->
          <div class="tab-pane fade" id="s-labs">
            <div class="card"><div class="card-body">
              <h6 class="mb-3">Lab Availability</h6>
              <div class="row g-3">
                <div class="col-md-6"><div class="card h-100"><div class="card-body"><div class="d-flex align-items-center justify-content-between"><h6 class="mb-0">Computer Lab 1</h6><span class="badge bg-success">Available</span></div><small class="text-muted">Desktop PCs</small><div class="d-flex justify-content-between mt-2"><span>Occupied</span><span>12 / 60</span></div><div class="progress" style="height:6px"><div class="progress-bar bg-success" style="width:20%"></div></div></div></div></div>
                <div class="col-md-6"><div class="card h-100"><div class="card-body"><div class="d-flex align-items-center justify-content-between"><h6 class="mb-0">Computer Lab 2</h6><span class="badge bg-danger">Full</span></div><small class="text-muted">Desktop PCs</small><div class="d-flex justify-content-between mt-2"><span>Occupied</span><span>60 / 60</span></div><div class="progress" style="height:6px"><div class="progress-bar bg-danger" style="width:100%"></div></div></div></div></div>
              </div>
            </div></div>
          </div>

          <!-- Timetable -->
          <div class="tab-pane fade" id="s-timetable">
            <div class="card"><div class="card-body">
              <h6 class="mb-3">Weekly Timetable</h6>
              <div class="table-responsive">
                <table class="table align-middle">
                  <thead><tr><th>Day</th><th>Time</th><th>Subject</th><th>Room</th><th>Faculty</th></tr></thead>
                  <tbody>
                    <tr><td>Monday</td><td>9:00-10:00</td><td>Data Structures</td><td>Lab 1</td><td>Dr. Smith</td></tr>
                    <tr><td>Monday</td><td>10:00-11:00</td><td>Database Systems</td><td>Room 301</td><td>Dr. Williams</td></tr>
                    <tr><td>Tuesday</td><td>9:00-10:00</td><td>Web Technologies</td><td>Lab 2</td><td>Prof. Brown</td></tr>
                  </tbody>
                </table>
              </div>
            </div></div>
          </div>
        </div>
      </div>
    </div>
    <script>
      document.addEventListener('DOMContentLoaded', function(){
        function parsePercent(text){
          const m = (text||'').toString().match(/(\d+)[%]?/); return m? parseInt(m[1],10): 0;
        }
        function avgAttendance(){
          const rows = document.querySelectorAll('#s_att_table tr');
          if (!rows.length) return 0;
          let sum=0, n=0; rows.forEach(r=>{ const pctCell = r.querySelector('td:nth-child(4) span'); if (pctCell){ sum+=parsePercent(pctCell.textContent); n++; }});
          return n? Math.round(sum/n): 0;
        }
        function avgMarks(){
          const table = document.querySelector('#s-marks table');
          if (!table) return 0;
          const rows = table.querySelectorAll('tbody tr');
          if (!rows.length) return 0;
          let sum=0, n=0; rows.forEach(r=>{ const pctCell = r.querySelector('td:nth-child(5) span'); if (pctCell){ sum+=parsePercent(pctCell.textContent); n++; }});
          return n? Math.round(sum/n): 0;
        }

        function calculatePrediction(attendance, marks){
          const attendanceWeight = 0.4, marksWeight = 0.6;
          const score = attendance*attendanceWeight + marks*marksWeight;
          const pred = { expectedGrade:'B', probability:0, passPercentage:0, riskLevel:'low', recs:[] };
          if (score>=90){ pred.expectedGrade='A+'; pred.probability=95; pred.passPercentage=99; pred.recs=['Excellent performance! Keep up the great work.','Consider mentoring peers to strengthen your knowledge.']; }
          else if (score>=85){ pred.expectedGrade='A'; pred.probability=90; pred.passPercentage=97; pred.recs=['Great job! Maintain consistent attendance.','Focus on scoring higher in upcoming assessments.']; }
          else if (score>=80){ pred.expectedGrade='B+'; pred.probability=85; pred.passPercentage=92; pred.recs=['Good performance. Aim for 90%+ in next assessment.','Improve attendance by 5% to boost overall score.']; }
          else if (score>=75){ pred.expectedGrade='B'; pred.probability=80; pred.passPercentage=88; pred.riskLevel='medium'; pred.recs=['Warning: Attendance below 85%. Attend all classes.','Focus on improving assignment scores.','Consider joining study groups.']; }
          else { pred.expectedGrade='C'; pred.probability=70; pred.passPercentage=75; pred.riskLevel='high'; pred.recs=['Critical: Immediate improvement needed in attendance.','Schedule a meeting with your faculty advisor.','Utilize additional study resources available.','Join remedial classes if available.']; }
          return pred;
        }

        let att = avgAttendance();
        let mk = avgMarks();
        let pred = calculatePrediction(att, mk);

        const gradeEl = document.getElementById('s_pred_grade'); if (gradeEl) gradeEl.textContent = pred.expectedGrade;
        const confEl = document.getElementById('s_conf'); if (confEl) confEl.textContent = pred.probability + '%';
        const confBar = document.getElementById('s_conf_bar'); if (confBar) confBar.style.width = pred.probability + '%';
        const passEl = document.getElementById('s_pass'); if (passEl) passEl.textContent = pred.passPercentage + '%';
        const passBar = document.getElementById('s_pass_bar'); if (passBar) passBar.style.width = pred.passPercentage + '%';
        const badge = document.getElementById('s_risk_badge');
        if (badge){
          if (pred.riskLevel==='low'){ badge.className='badge bg-success'; badge.textContent='On Track'; }
          else if (pred.riskLevel==='medium'){ badge.className='badge bg-warning text-dark'; badge.textContent='Needs Focus'; }
          else { badge.className='badge bg-danger'; badge.textContent='At Risk'; }
        }
        const list = document.getElementById('s_recs');
        if (list){ list.innerHTML=''; pred.recs.forEach(r=>{ const li=document.createElement('li'); li.textContent=r; list.appendChild(li); }); }
        // KPI mirrors if available
        const kpiAtt = document.getElementById('kpi_att_pct'); if (kpiAtt) kpiAtt.textContent = att + '%';
        const kpiAttBar = document.getElementById('kpi_att_bar'); if (kpiAttBar) kpiAttBar.style.width = att + '%';
        const kpiMk = document.getElementById('kpi_marks_pct'); if (kpiMk) kpiMk.textContent = mk + '%';
        const kpiMkBar = document.getElementById('kpi_marks_bar'); if (kpiMkBar) kpiMkBar.style.width = mk + '%';

        // Try backend metrics for more accurate numbers
        const sBase = window.location.pathname.split('/jsp/')[0];
        fetch(sBase + '/api/student/metrics', { credentials: 'include' })
          .then(r => r.ok ? r.json() : Promise.reject(r.status))
          .then(d => {
            if (typeof d.attendancePercentage === 'number') att = Math.round(d.attendancePercentage);
            if (typeof d.avgMarks === 'number') mk = Math.round(d.avgMarks);
            pred = calculatePrediction(att, mk);
            // Update UI with backend-powered values
            const gradeEl2 = document.getElementById('s_pred_grade'); if (gradeEl2) gradeEl2.textContent = pred.expectedGrade;
            const confEl2 = document.getElementById('s_conf'); if (confEl2) confEl2.textContent = pred.probability + '%';
            const confBar2 = document.getElementById('s_conf_bar'); if (confBar2) confBar2.style.width = pred.probability + '%';
            const passEl2 = document.getElementById('s_pass'); if (passEl2) passEl2.textContent = pred.passPercentage + '%';
            const passBar2 = document.getElementById('s_pass_bar'); if (passBar2) passBar2.style.width = pred.passPercentage + '%';
            const badge2 = document.getElementById('s_risk_badge'); if (badge2){ badge2.className = pred.riskLevel==='low'?'badge bg-success':(pred.riskLevel==='medium'?'badge bg-warning text-dark':'badge bg-danger'); badge2.textContent = pred.riskLevel==='low'?'On Track':(pred.riskLevel==='medium'?'Needs Focus':'At Risk'); }
            const list2 = document.getElementById('s_recs'); if (list2){ list2.innerHTML=''; pred.recs.forEach(r=>{ const li=document.createElement('li'); li.textContent=r; list2.appendChild(li); }); }
            const kpiAtt2 = document.getElementById('kpi_att_pct'); if (kpiAtt2) kpiAtt2.textContent = att + '%';
            const kpiAttBar2 = document.getElementById('kpi_att_bar'); if (kpiAttBar2) kpiAttBar2.style.width = att + '%';
            const kpiMk2 = document.getElementById('kpi_marks_pct'); if (kpiMk2) kpiMk2.textContent = mk + '%';
            const kpiMkBar2 = document.getElementById('kpi_marks_bar'); if (kpiMkBar2) kpiMkBar2.style.width = mk + '%';
          })
          .catch(()=>{/* fallback already rendered */});

        // Attendance Overview (per-subject percentage from Attendance table)
        (function(){
          const labels = []; const data = [];
          document.querySelectorAll('#s_att_table tr').forEach(tr => {
            const tds = tr.querySelectorAll('td');
            if (tds.length >= 4){
              labels.push(tds[0].textContent.trim());
              const pct = (tds[3].querySelector('span')?.textContent || '0').replace('%','');
              data.push(parseInt(pct,10) || 0);
            }
          });
          const el = document.getElementById('s_attendance_chart');
          if (el && el.getContext){
            const attChart = new Chart(el.getContext('2d'), {
              type: 'bar',
              data: { labels, datasets: [{ label:'Attendance %', data, backgroundColor:'#3b82f6' }]},
              options: { responsive:true, scales:{ y:{ beginAtZero:true, max:100 }}, plugins:{ legend:{ display:false }}}
            });
            window.sCharts = window.sCharts || {}; window.sCharts.att = attChart;
          }
        })();

        // Performance Trends (overall % from Marks table)
        (function(){
          const labels = []; const data = [];
          const rows = document.querySelectorAll('#s-marks tbody tr, #s-marks table tbody tr');
          rows.forEach(tr => {
            const tds = tr.querySelectorAll('td');
            if (tds.length >= 5){
              labels.push(tds[0].textContent.trim());
              const pct = (tds[4].querySelector('span')?.textContent || '0').replace('%','');
              data.push(parseInt(pct,10) || 0);
            }
          });
          const el = document.getElementById('s_performance_chart');
          if (el && el.getContext){
            const perfChart = new Chart(el.getContext('2d'), {
              type: 'line',
              data: { labels, datasets: [{ label:'Overall %', data, borderColor:'#10b981', backgroundColor:'rgba(16,185,129,0.1)', fill:true, tension:0.3 }]},
              options: { responsive:true, scales:{ y:{ beginAtZero:true, max:100 }}}
            });
            window.sCharts = window.sCharts || {}; window.sCharts.perf = perfChart;
          }
        })();

        // Ensure charts paint when tab becomes visible
        const overviewTabBtn = document.querySelector('button[data-bs-target="#s-overview"]');
        if (overviewTabBtn){
          overviewTabBtn.addEventListener('shown.bs.tab', function(){
            if (window.sCharts){
              if (window.sCharts.att) try{ window.sCharts.att.resize(); }catch(e){}
              if (window.sCharts.perf) try{ window.sCharts.perf.resize(); }catch(e){}
            }
          });
        }

        // Sustainability charts
        const energyEl = document.getElementById('s_energy_chart');
        if (energyEl && energyEl.getContext) {
          const energyCtx = energyEl.getContext('2d');
          new Chart(energyCtx, {
            type: 'bar',
            data: {
              labels: ['Mon','Tue','Wed','Thu','Fri','Sat'],
              datasets: [
                { label: 'Current Usage (kWh)', data: [145,152,138,148,155,95], backgroundColor: '#ef4444' },
                { label: 'Optimized (kWh)', data: [120,125,115,122,128,85], backgroundColor: '#10b981' }
              ]
            },
            options: { responsive:true, plugins:{ legend:{ position:'bottom' }}}
          });
        }

        const monthlyEl = document.getElementById('s_monthly_chart');
        if (monthlyEl && monthlyEl.getContext) {
          const monthlyCtx = monthlyEl.getContext('2d');
          new Chart(monthlyCtx, {
            type: 'line',
            data: {
              labels: ['May','Jun','Jul','Aug','Sep','Oct'],
              datasets: [
                { label:'Energy Saved (kWh)', data:[234,256,289,312,345,378], borderColor:'#10b981', backgroundColor:'rgba(16,185,129,0.1)', tension:0.3, fill:true },
                { label:'Paperless Docs', data:[450,520,680,820,1050,1280], borderColor:'#3b82f6', backgroundColor:'rgba(59,130,246,0.1)', tension:0.3, fill:true },
                { label:'Carbon Reduced (kg)', data:[180,195,210,225,240,255], borderColor:'#8b5cf6', backgroundColor:'rgba(139,92,246,0.1)', tension:0.3, fill:true }
              ]
            },
            options: { responsive:true, plugins:{ legend:{ position:'bottom' }}, scales:{ y:{ beginAtZero:true }}}
          });
        }
      });
    </script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <!-- Side Navigation -->
    <div class="side-nav shadow-sm">
        <div class="p-3 border-bottom">
            <div class="d-flex align-items-center">
                <i class="bi bi-mortarboard-fill text-primary me-2 fs-4"></i>
                <h5 class="mb-0">SCRMS</h5>
            </div>
        </div>
        <div class="p-3 border-bottom">
            <div class="d-flex align-items-center">
                <div class="me-3">
                    <div class="rounded-circle bg-primary text-white p-2" style="width: 40px; height: 40px; display: flex; align-items: center; justify-content: center;">
                        ${fn:substring(student.name,0,1)}
                    </div>
                </div>
                <div>
                    <h6 class="mb-0">${student.name}</h6>
                    <small class="text-muted">${student.department}</small>
                </div>
            </div>
        </div>
        <nav class="mt-3">
            <a href="#dashboard" class="nav-link active" data-bs-toggle="tab">
                <i class="bi bi-speedometer2"></i> Dashboard
            </a>
            <a href="#performance" class="nav-link" data-bs-toggle="tab">
                <i class="bi bi-graph-up"></i> Performance
            </a>
            <a href="#attendance" class="nav-link" data-bs-toggle="tab">
                <i class="bi bi-calendar-check"></i> Attendance
            </a>
            <a href="#resources" class="nav-link" data-bs-toggle="tab">
                <i class="bi bi-book"></i> Resources
            </a>
            <a href="#predictions" class="nav-link" data-bs-toggle="tab">
                <i class="bi bi-robot"></i> AI Predictions
            </a>
            <a href="ai-dashboard" class="nav-link">
                <i class="bi bi-brain"></i> AI Analytics
            </a>
            <div class="mt-auto p-3">
                <a href="../login?logout=true" class="nav-link text-danger">
                    <i class="bi bi-box-arrow-right"></i> Logout
                </a>
            </div>
        </nav>
    </div>

    <!-- Main Content -->
    <div class="main-content">
        <div class="tab-content">
            <!-- Dashboard Tab -->
            <div class="tab-pane fade show active" id="dashboard">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h4>Overview</h4>
                    <button class="btn btn-primary" id="refreshData">
                        <i class="bi bi-arrow-clockwise"></i> Refresh
                    </button>
                </div>

                <!-- KPI Cards -->
                <div class="row g-4 mb-4">
                    <div class="col-md-3">
                        <div class="floating-card h-100">
                            <div class="card-body">
                                <div class="d-flex align-items-center justify-content-between mb-2">
                                    <span class="text-muted">Average Attendance</span>
                                    <i class="bi bi-calendar-check text-primary"></i>
                                </div>
                                <div class="d-flex align-items-end justify-content-between">
                                    <h3 id="kpiAttendance" class="mb-0">--%</h3>
                                    <div class="w-50">
                                        <div class="progress" style="height:8px"><div id="kpiAttendanceBar" class="progress-bar bg-primary" style="width:0%"></div></div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="floating-card h-100">
                            <div class="card-body">
                                <div class="d-flex align-items-center justify-content-between mb-2">
                                    <span class="text-muted">Average Marks</span>
                                    <i class="bi bi-graph-up text-success"></i>
                                </div>
                                <div class="d-flex align-items-end justify-content-between">
                                    <h3 id="kpiAvgMarks" class="mb-0">--%</h3>
                                    <div class="w-50">
                                        <div class="progress" style="height:8px"><div id="kpiAvgMarksBar" class="progress-bar bg-success" style="width:0%"></div></div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="floating-card h-100">
                            <div class="card-body">
                                <div class="d-flex align-items-center justify-content-between mb-2">
                                    <span class="text-muted">Subjects Enrolled</span>
                                    <i class="bi bi-journal-text text-info"></i>
                                </div>
                                <div class="d-flex align-items-end justify-content-between">
                                    <h3 id="kpiSubjects" class="mb-0">--</h3>
                                    <a href="#performance" class="small">All subjects</a>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="floating-card h-100">
                            <div class="card-body">
                                <div class="d-flex align-items-center justify-content-between mb-2">
                                    <span class="text-muted">Pending Assignments</span>
                                    <i class="bi bi-list-task text-warning"></i>
                                </div>
                                <div class="d-flex align-items-end justify-content-between">
                                    <h3 id="kpiPending" class="mb-0">--</h3>
                                    <a href="#resources" class="small">Due this week</a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- AI Performance Prediction & Recommendations -->
                <div class="row g-4 mb-4">
                    <div class="col-lg-8">
                        <div class="floating-card ai-prediction">
                            <div class="card-body">
                                <div class="d-flex align-items-center justify-content-between mb-3">
                                    <h5 class="mb-0"><i class="bi bi-robot me-2"></i>AI Performance Prediction</h5>
                                    <span id="aiStatus" class="badge bg-success">On Track</span>
                                </div>
                                <div class="row g-3">
                                    <div class="col-md-4">
                                        <div class="p-3 rounded border bg-white">
                                            <div class="text-muted small">Predicted Grade</div>
                                            <div id="predictedGrade" class="display-6">--</div>
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="p-3 rounded border bg-white">
                                            <div class="text-muted small">Confidence Score</div>
                                            <div id="aiConfidence" class="h3 mb-0">--%</div>
                                            <div class="progress" style="height:6px"><div id="aiConfidenceBar" class="progress-bar bg-info" style="width:0%"></div></div>
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="p-3 rounded border bg-white">
                                            <div class="text-muted small">Pass Probability</div>
                                            <div id="passProb" class="h3 mb-0">--%</div>
                                            <div class="progress" style="height:6px"><div id="passProbBar" class="progress-bar bg-success" style="width:0%"></div></div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-4">
                        <div class="floating-card">
                            <div class="card-body">
                                <h5 class="mb-3"><i class="bi bi-lightbulb me-2"></i>AI Recommendations</h5>
                                <ul class="mb-0">
                                    <li>Maintain consistent attendance.</li>
                                    <li>Focus on scoring higher in upcoming assessments.</li>
                                    <li>Allocate more hours to low-scoring subjects.</li>
                                </ul>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Attendance and Performance Charts -->
                <div class="row g-4 mb-4">
                    <div class="col-lg-6">
                        <div class="floating-card h-100">
                            <div class="card-body">
                                <h5 class="card-title mb-3">Attendance Overview</h5>
                                <canvas id="attendanceOverviewChart" height="250"></canvas>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-6">
                        <div class="floating-card h-100">
                            <div class="card-body">
                                <h5 class="card-title mb-3">Performance Trends</h5>
                                <canvas id="performanceChart" height="250"></canvas>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Sustainability Dashboard -->
                <div class="floating-card p-3" style="background: #ecfdf5">
                    <div class="card-body">
                        <h5 class="mb-3"><i class="bi bi-leaf me-2"></i>Sustainability Dashboard</h5>
                        <div class="row g-4 mb-3">
                            <div class="col-md-2 col-6"><div class="p-3 bg-white rounded border h-100"><div class="text-muted small">Energy Saved</div><div id="energySaved" class="h5 mb-0">-- kWh</div></div></div>
                            <div class="col-md-2 col-6"><div class="p-3 bg-white rounded border h-100"><div class="text-muted small">Paperless Documents</div><div id="paperlessDocs" class="h5 mb-0">--</div></div></div>
                            <div class="col-md-2 col-6"><div class="p-3 bg-white rounded border h-100"><div class="text-muted small">Carbon Reduced</div><div id="carbonReduced" class="h5 mb-0">-- kg</div></div></div>
                            <div class="col-md-2 col-6"><div class="p-3 bg-white rounded border h-100"><div class="text-muted small">Water Saved</div><div id="waterSaved" class="h5 mb-0">-- L</div></div></div>
                            <div class="col-md-2 col-6"><div class="p-3 bg-white rounded border h-100"><div class="text-muted small">Recycling Rate</div><div id="recyclingRate" class="h5 mb-0">--%</div></div></div>
                            <div class="col-md-2 col-6"><div class="p-3 bg-white rounded border h-100"><div class="text-muted small">Green Score</div><div id="greenScore" class="h5 mb-0">--/100</div></div></div>
                        </div>
                        <div class="row g-4">
                            <div class="col-lg-6">
                                <div class="bg-white rounded border p-3 h-100">
                                    <h6>Daily Energy Consumption</h6>
                                    <canvas id="energyBarChart" height="220"></canvas>
                                </div>
                            </div>
                            <div class="col-lg-6">
                                <div class="bg-white rounded border p-3 h-100">
                                    <h6>Monthly Impact Trends</h6>
                                    <canvas id="monthlyImpactChart" height="220"></canvas>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Other Tabs Content -->
            <div class="tab-pane fade" id="performance">
                <!-- Performance Content -->
                <div class="performance-content">
                    <h4 class="mb-4">Academic Performance</h4>
                    <div class="row g-4">
                        <div class="col-md-6">
                            <div class="floating-card performance-indicator">
                                <h5>Overall GPA Trend</h5>
                                <canvas id="gpaChart" height="250"></canvas>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="floating-card performance-indicator">
                                <h5>Subject Performance</h5>
                                <canvas id="subjectChart" height="250"></canvas>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-pane fade" id="attendance">
                <!-- Attendance Content -->
                <div class="attendance-content">
                    <h4 class="mb-4">Attendance Records</h4>
                    <div class="floating-card">
                        <div class="card-body">
                            <canvas id="attendanceChart" height="300"></canvas>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-pane fade" id="resources">
                <!-- Resources Content -->
                <div class="resources-content">
                    <h4 class="mb-4">Resource Management</h4>
                    <div class="row g-4">
                        <div class="col-md-6">
                            <div class="floating-card h-100">
                                <div class="card-body">
                                    <h5>Lab Bookings</h5>
                                    <div id="labBookingCalendar"></div>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="floating-card h-100">
                                <div class="card-body">
                                    <h5>Equipment Status</h5>
                                    <div class="table-responsive">
                                        <table class="table modern-table">
                                            <thead>
                                                <tr>
                                                    <th>Equipment</th>
                                                    <th>Status</th>
                                                    <th>Action</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <tr>
                                                    <td>Lab Computer #1</td>
                                                    <td><span class="badge bg-success">Available</span></td>
                                                    <td><button class="btn btn-sm btn-primary">Book</button></td>
                                                </tr>
                                                <tr>
                                                    <td>Lab Computer #2</td>
                                                    <td><span class="badge bg-warning">Maintenance</span></td>
                                                    <td><button class="btn btn-sm btn-primary" disabled>Book</button></td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-pane fade" id="predictions">
                <!-- AI Predictions Content -->
                <div class="predictions-content">
                    <h4 class="mb-4">AI Performance Predictions</h4>
                    <div class="row g-4">
                        <div class="col-md-6">
                            <div class="floating-card ai-prediction">
                                <div class="card-body">
                                    <h5>Academic Performance Prediction</h5>
                                    <div class="d-flex align-items-center mb-3">
                                        <div class="me-3">
                                <div id="predictedGrade" class="display-4">--</div>
                                <div class="text-muted">Predicted Grade</div>
                                        </div>
                                        <div class="flex-grow-1">
                                            <div class="progress" style="height: 8px;">
                                                <div class="progress-bar bg-success" style="width: 92%"></div>
                                            </div>
                                            <small class="text-muted">92% Confidence</small>
                                        </div>
                                    </div>
                                    <p>Based on your current performance and attendance patterns, you're on track for excellent results.</p>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="floating-card ai-prediction">
                                <div class="card-body">
                                    <h5>Resource Optimization</h5>
                                    <div id="resourcePredictionChart"></div>
                                    <p class="mt-3">Recommended study hours distribution across subjects based on your learning patterns.</p>
                                </div>
                            </div>
                        </div>
                    </div>
        </div>
        <div class="col-md-3">
            <div class="floating-card h-100">
                <div class="card-body">
                    <h5 class="card-title mb-3">Average Marks</h5>
                    <div id="kpiAvgMarks" class="display-4">--%</div>
                    <div class="progress" style="height: 8px;">
                        <div id="kpiAvgMarksBar" class="progress-bar bg-success" style="width: 0%"></div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="floating-card h-100">
                <div class="card-body">
                    <h5 class="card-title mb-3">Subjects</h5>
                    <div id="kpiSubjects" class="display-4">--</div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="floating-card h-100">
                <div class="card-body">
                    <h5 class="card-title mb-3">Pending Assignments</h5>
                    <div id="kpiPending" class="display-4">--</div>
                </div>
            </div>
        </div>
    </div>

    <!-- AI Prediction and Recommendations -->
    <div class="row g-4 mb-4">
        <div class="col-md-6">
            <div class="floating-card ai-prediction">
                <div class="card-body">
                    <h5>Academic Performance Prediction</h5>
                    <div class="d-flex align-items-center mb-3">
                        <div class="me-3">
                            <div id="predictedGrade" class="display-4">--</div>
                            <div class="text-muted">Predicted Grade</div>
                        </div>
                        <div class="flex-grow-1">
                            <div class="progress" style="height: 8px;">
                                <div class="progress-bar bg-success" style="width: 92%"></div>
                            </div>
                            <small class="text-muted">92% Confidence</small>
                        </div>
                    </div>
                    <p>Based on your current performance and attendance patterns, you're on track for excellent results.</p>
                </div>
            </div>
        </div>
        <div class="col-md-6">
            <div class="floating-card ai-prediction">
                <div class="card-body">
                    <h5>Resource Optimization</h5>
                    <div id="resourcePredictionChart"></div>
                    <p class="mt-3">Recommended study hours distribution across subjects based on your learning patterns.</p>
                </div>
            </div>
        </div>
    </div>
                    return r.json();
                })
                .then(metrics => {
                    const attendance = parseFloat(metrics.attendancePercentage) || 75;
                    const avgMarks = parseFloat(metrics.avgMarks) || 75;
                    const participation = parseFloat(metrics.participation) || 70;

                    const params = new URLSearchParams();
                    params.append('action', 'performance');
                    params.append('attendance', attendance);
                    params.append('avgMarks', avgMarks);
                    params.append('participation', participation);

                    return fetch('${pageContext.request.contextPath}/predict', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                        body: params.toString()
                    }).then(r => r.json()).then(data => ({ data, attendance, avgMarks, participation }));
                })
                .then(({ data, attendance, avgMarks, participation }) => {
                    if (!data) return;
                    if (data.score !== undefined) {
                        const pct = Math.max(0, Math.min(100, Math.round(data.score)));
                        const el = document.getElementById('studentPredictionValue');
                        if (el) el.textContent = pct + '%';
                        const grade = document.getElementById('predictedGrade');
                        if (grade) grade.textContent = (pct>90? 'A+': pct>80? 'A': pct>70? 'B': 'C');

                        // Simple heuristics for confidence and pass probability
                        const confidence = Math.round(0.6*pct + 0.2*attendance + 0.2*participation);
                        const passProb = Math.round(Math.max(pct, avgMarks));
                        const confEl = document.getElementById('aiConfidence');
                        const confBar = document.getElementById('aiConfidenceBar');
                        if (confEl) confEl.textContent = confidence + '%';
                        if (confBar) confBar.style.width = confidence + '%';
                        const passEl = document.getElementById('passProb');
                        const passBar = document.getElementById('passProbBar');
                        if (passEl) passEl.textContent = passProb + '%';
                        if (passBar) passBar.style.width = passProb + '%';

                        const status = document.getElementById('aiStatus');
                        if (status) {
                            status.className = 'badge ' + (pct<60 ? 'bg-danger' : pct<75 ? 'bg-warning' : 'bg-success');
                            status.textContent = pct<60 ? 'At Risk' : pct<75 ? 'Monitor' : 'On Track';
                        }
                    }
                })
                .catch(err => console.error('Prediction error', err));
        }
        document.addEventListener('DOMContentLoaded', function() {
            // Performance Chart
            const performanceCtx = document.getElementById('performanceChart').getContext('2d');
            new Chart(performanceCtx, {
                type: 'line',
                data: {
                    labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
                    datasets: [{
                        label: 'Academic Performance',
                        data: [75, 82, 85, 88, 85, 92],
                        borderColor: '#2563eb',
                        backgroundColor: 'rgba(37, 99, 235, 0.1)',
                        tension: 0.4,
                        fill: true
                    }]
                },
                options: {
                    responsive: true,
                    plugins: {
                        legend: {
                            display: false
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            max: 100,
                            ticks: {
                                callback: function(value) {
                                    return value + '%';
                                }
                            }
                        }
                    }
                }
            });

            // GPA Chart
            const gpaCtx = document.getElementById('gpaChart').getContext('2d');
            new Chart(gpaCtx, {
                type: 'line',
                data: {
                    labels: ['Sem 1', 'Sem 2', 'Sem 3', 'Sem 4'],
                    datasets: [{
                        label: 'GPA',
                        data: [3.5, 3.7, 3.8, 3.9],
                        borderColor: '#22c55e',
                        backgroundColor: 'rgba(34, 197, 94, 0.1)',
                        tension: 0.4,
                        fill: true
                    }]
                },
                options: {
                    responsive: true,
                    plugins: {
                        legend: {
                            display: false
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: false,
                            min: 2.0,
                            max: 4.0
                        }
                    }
                }
            });

            // Subject Performance Chart
            const subjectCtx = document.getElementById('subjectChart').getContext('2d');
            new Chart(subjectCtx, {
                type: 'radar',
                data: {
                    labels: ['Mathematics', 'Physics', 'Computer Science', 'English', 'History'],
                    datasets: [{
                        label: 'Current Performance',
                        data: [85, 78, 92, 88, 75],
                        borderColor: '#6366f1',
                        backgroundColor: 'rgba(99, 102, 241, 0.2)'
                    }]
                },
                options: {
                    responsive: true,
                    plugins: {
                        legend: {
                            display: false
                        }
                    },
                    scales: {
                        r: {
                            beginAtZero: true,
                            max: 100
                        }
                    }
                }
            });

            // Attendance Chart
            const attendanceCtx = document.getElementById('attendanceChart').getContext('2d');
            new Chart(attendanceCtx, {
                type: 'bar',
                data: {
                    labels: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'],
                    datasets: [{
                        label: 'Present',
                        data: [90, 85, 95, 88, 92],
                        backgroundColor: '#22c55e'
                    }, {
                        label: 'Absent',
                        data: [10, 15, 5, 12, 8],
                        backgroundColor: '#ef4444'
                    }]
                },
                options: {
                    responsive: true,
                    scales: {
                        x: {
                            stacked: true
                        },
                        y: {
                            stacked: true,
                            max: 100
                        }
                    }
                }
            });

            // Resource Prediction Chart
            if (document.getElementById('resourcePredictionChart')) {
                const resourceOptions = {
                    series: [{
                        name: 'Recommended Hours',
                        data: [4, 3, 5, 2, 3]
                    }],
                    chart: {
                        type: 'bar',
                        height: 250
                    },
                    plotOptions: {
                        bar: {
                            borderRadius: 4
                        }
                    },
                    xaxis: {
                        categories: ['Mathematics', 'Physics', 'Computer Science', 'English', 'History']
                    },
                    colors: ['#6366f1']
                };

                const resourceChart = new ApexCharts(document.getElementById('resourcePredictionChart'), resourceOptions);
                resourceChart.render();
            }

            // Mobile Navigation Toggle
            const toggleNav = document.createElement('button');
            toggleNav.className = 'btn btn-primary position-fixed d-md-none';
            toggleNav.style.cssText = 'top: 1rem; right: 1rem; z-index: 1001;';
            toggleNav.innerHTML = '<i class="bi bi-list"></i>';
            document.body.appendChild(toggleNav);

            toggleNav.addEventListener('click', () => {
                document.querySelector('.side-nav').classList.toggle('show');
            });

            // Hide mobile nav when clicking outside
            document.addEventListener('click', (e) => {
                const sideNav = document.querySelector('.side-nav');
                const targetEl = e.target;
                if (targetEl !== toggleNav && !sideNav.contains(targetEl)) {
                    sideNav.classList.remove('show');
                }
            });

            // Refresh Data Button
            document.getElementById('refreshData').addEventListener('click', function() {
                this.disabled = true;
                const icon = this.querySelector('i');
                icon.classList.add('spin');
                
                // Simulate data refresh
                setTimeout(() => {
                    this.disabled = false;
                    icon.classList.remove('spin');
                    // Show success toast
                    showToast('Data refreshed successfully!', 'success');
                }, 1000);
            });
        });

        // Toast Notification Function
        function showToast(message, type = 'info') {
            const toast = document.createElement('div');
            toast.className = `toast bg-${type} text-white`;
            toast.innerHTML = message;
            document.body.appendChild(toast);

            setTimeout(() => {
                toast.remove();
            }, 3000);
        }
    </script>
</body>
</html>
