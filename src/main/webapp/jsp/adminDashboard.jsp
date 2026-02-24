<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>SCRMS - Admin Dashboard</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link href="../css/modern.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/apexcharts"></script>
    <style>
        /* Hide legacy layout below to show modern tabbed UI */
        .side-nav, .main-content { display: none !important; }
        .side-nav { width: 260px; position: fixed; left:0; top:0; bottom:0; background:white; border-right:1px solid rgba(0,0,0,0.06); z-index:1000; }
        .main-content { margin-left:260px; padding: 2rem; min-height:100vh; background: var(--background-light); }
        .stat-card { border-radius: 1rem; padding:1.25rem }
        @media (max-width: 768px) { .side-nav { transform: translateX(-100%);} .main-content{ margin-left:0; } .side-nav.show { transform: translateX(0);} }
    </style>
</head>
<body>
    <!-- Modern Admin Dashboard (Tabbed UI) -->
    <div class="min-vh-100" style="background: linear-gradient(135deg,#f8fafc,#eff6ff);">
      <div class="container py-4">
        <!-- Header -->
        <div class="d-flex align-items-center justify-content-between mb-4">
          <div class="d-flex align-items-center gap-3">
            <div class="rounded-3 p-2" style="background: linear-gradient(135deg,#334155,#2563eb);"><i class="bi bi-shield-lock text-white"></i></div>
            <div>
              <h5 class="mb-0 text-dark">SCRMS</h5>
              <small class="text-muted">Admin Portal</small>
            </div>
          </div>
          <div class="d-flex align-items-center gap-3">
            <div class="text-end d-none d-sm-block">
              <div class="fw-semibold">${admin.name}</div>
              <small class="text-muted">${admin.email}</small>
            </div>
            <a href="${pageContext.request.contextPath}/login?logout=true" class="btn btn-outline-secondary btn-sm"><i class="bi bi-box-arrow-right me-1"></i>Logout</a>
          </div>
        </div>

        <!-- Tabs -->
        <ul class="nav nav-pills nav-fill mb-3" role="tablist">
          <li class="nav-item"><button class="nav-link active" data-bs-toggle="tab" data-bs-target="#a-overview" type="button">Overview</button></li>
          <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#a-users" type="button">Users</button></li>
          <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#a-labs" type="button">Labs</button></li>
          <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#a-maint" type="button">Maintenance</button></li>
          <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#a-announce" type="button">Announcements</button></li>
          <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#a-sustain" type="button">Sustainability</button></li>
        </ul>

        <div class="tab-content">
          <!-- Overview -->
          <div class="tab-pane fade show active" id="a-overview">
            <div class="row g-3 mb-3">
              <div class="col-md-4">
                <div class="card border-0" style="background: linear-gradient(135deg,#eff6ff,#dbeafe)"><div class="card-body"><div class="small text-muted">Total Students</div><div class="h4 text-primary">1,250</div><div class="text-success small"><i class="bi bi-graph-up"></i> +5.2% from last month</div></div></div>
              </div>
              <div class="col-md-4">
                <div class="card border-0" style="background: linear-gradient(135deg,#f3e8ff,#e9d5ff)"><div class="card-body"><div class="small text-muted">Total Faculty</div><div class="h4 text-purple">85</div><div class="text-success small"><i class="bi bi-graph-up"></i> +2 new</div></div></div>
              </div>
              <div class="col-md-4">
                <div class="card border-0" style="background: linear-gradient(135deg,#ffedd5,#fed7aa)"><div class="card-body"><div class="small text-muted">Total Labs</div><div class="h4 text-warning">12</div><div class="text-primary small"><i class="bi bi-cpu"></i> Monitored</div></div></div>
              </div>
            </div>

            <div class="row g-3">
              <div class="col-lg-6"><div class="card h-100"><div class="card-body"><h6>System Analytics</h6><canvas id="a_system_chart" height="220"></canvas></div></div></div>
              <div class="col-lg-6"><div class="card h-100"><div class="card-body"><h6>Active Sessions</h6><canvas id="a_sessions_chart" height="220"></canvas></div></div></div>
            </div>
          </div>

          <!-- Users -->
          <div class="tab-pane fade" id="a-users">
            <div class="card"><div class="card-body">
              <div class="d-flex align-items-center justify-content-between mb-3">
                <div>
                  <h6 class="mb-0">User Management</h6>
                  <small class="text-muted">Manage students, faculty, and admins</small>
                </div>
                <button class="btn btn-primary btn-sm js-add-user"><i class="bi bi-person-plus me-1"></i>Add User</button>
              </div>
              <div class="table-responsive">
                <table class="table align-middle">
                  <thead><tr><th>ID</th><th>Name</th><th>Role</th><th>Email</th><th>Status</th><th>Actions</th></tr></thead>
                  <tbody>
                    <tr><td>U001</td><td>Alex Johnson</td><td><span class="badge bg-primary">Student</span></td><td>alex@college.edu</td><td><span class="badge bg-success">Active</span></td><td><div class="d-flex gap-2"><button class="btn btn-outline-secondary btn-sm">Edit</button><button class="btn btn-outline-danger btn-sm">Delete</button></div></td></tr>
                    <tr><td>U002</td><td>Dr. Sarah Williams</td><td><span class="badge bg-secondary">Faculty</span></td><td>sarah@college.edu</td><td><span class="badge bg-success">Active</span></td><td><div class="d-flex gap-2"><button class="btn btn-outline-secondary btn-sm">Edit</button><button class="btn btn-outline-danger btn-sm">Delete</button></div></td></tr>
                  </tbody>
                </table>
              </div>
            </div></div>
          </div>

          <!-- Labs -->
          <div class="tab-pane fade" id="a-labs">
            <div class="card"><div class="card-body">
              <div class="d-flex align-items-center justify-content-between mb-3">
                <div>
                  <h6 class="mb-0">Lab Management</h6>
                  <small class="text-muted">Manage lab resources and schedules</small>
                </div>
                <button class="btn btn-primary btn-sm js-add-lab"><i class="bi bi-plus-lg me-1"></i>Add Lab</button>
              </div>
              <div class="table-responsive">
                <table class="table align-middle">
                  <thead><tr><th>ID</th><th>Lab Name</th><th>Capacity</th><th>Equipment</th><th>Status</th><th>Actions</th></tr></thead>
                  <tbody>
                    <tr><td>L001</td><td>Computer Lab 1</td><td>60</td><td>Desktop PCs</td><td><span class="badge bg-success">Available</span></td><td><div class="d-flex gap-2"><button class="btn btn-outline-secondary btn-sm">Edit</button><button class="btn btn-outline-secondary btn-sm">Schedule</button></div></td></tr>
                    <tr><td>L002</td><td>Computer Lab 2</td><td>60</td><td>Desktop PCs</td><td><span class="badge bg-info">Occupied</span></td><td><div class="d-flex gap-2"><button class="btn btn-outline-secondary btn-sm">Edit</button><button class="btn btn-outline-secondary btn-sm">Schedule</button></div></td></tr>
                  </tbody>
                </table>
              </div>
            </div></div>
          </div>

          <!-- Maintenance -->
          <div class="tab-pane fade" id="a-maint">
            <div class="card"><div class="card-body">
              <h6 class="mb-3">Maintenance Requests</h6>
              <div class="table-responsive">
                <table class="table align-middle">
                  <thead><tr><th>ID</th><th>Lab</th><th>Issue</th><th>Priority</th><th>Status</th><th>Date</th><th>Update</th></tr></thead>
                  <tbody>
                    <tr><td>M001</td><td>Computer Lab 1</td><td>AC not working</td><td><span class="badge bg-danger">High</span></td><td><span class="badge bg-secondary">Pending</span></td><td>2025-10-20</td><td><select class="form-select form-select-sm w-auto"><option>In Progress</option><option>Resolved</option><option>Cancelled</option></select></td></tr>
                    <tr><td>M002</td><td>Network Lab</td><td>5 PCs need repair</td><td><span class="badge bg-warning">Medium</span></td><td><span class="badge bg-info">In Progress</span></td><td>2025-10-18</td><td><select class="form-select form-select-sm w-auto"><option>Resolved</option><option>Cancelled</option></select></td></tr>
                  </tbody>
                </table>
              </div>
            </div></div>
          </div>

          <!-- Announcements -->
          <div class="tab-pane fade" id="a-announce">
            <div class="card"><div class="card-body">
              <h6 class="mb-3">Create Announcement</h6>
              <div class="row g-3 mb-3">
                <div class="col-md-6"><label class="form-label">Title</label><input class="form-control" placeholder="Announcement title" /></div>
                <div class="col-md-6"><label class="form-label">Priority</label><select class="form-select"><option>Low</option><option>Medium</option><option>High</option></select></div>
                <div class="col-12"><label class="form-label">Message</label><textarea class="form-control" rows="3" placeholder="Announcement message..."></textarea></div>
                <div class="col-md-6"><label class="form-label">Target Audience</label><select class="form-select"><option>All Users</option><option>Students</option><option>Faculty</option></select></div>
              </div>
              <div class="d-grid"><button class="btn btn-primary js-publish-ann"><i class="bi bi-bell me-2"></i>Publish Announcement</button></div>
            </div></div>
            <div class="card mt-3"><div class="card-body">
              <h6 class="mb-3">Recent Announcements</h6>
              <div class="table-responsive">
                <table class="table align-middle"><thead><tr><th>Title</th><th>Date</th><th>Priority</th><th>Actions</th></tr></thead><tbody>
                  <tr><td>Mid-term exams scheduled</td><td>2025-10-15</td><td><span class="badge bg-danger">High</span></td><td><div class="d-flex gap-2"><button class="btn btn-outline-secondary btn-sm">Edit</button><button class="btn btn-outline-danger btn-sm">Delete</button></div></td></tr>
                  <tr><td>New lab equipment arrival</td><td>2025-10-18</td><td><span class="badge bg-secondary">Medium</span></td><td><div class="d-flex gap-2"><button class="btn btn-outline-secondary btn-sm">Edit</button><button class="btn btn-outline-danger btn-sm">Delete</button></div></td></tr>
                </tbody></table>
              </div>
            </div></div>
          </div>

          <!-- Sustainability -->
          <div class="tab-pane fade" id="a-sustain">
            <div class="card"><div class="card-body">
              <h6 class="mb-3">Sustainability Metrics</h6>
              <div class="row g-3">
                <div class="col-md-4"><div class="p-3 bg-white rounded border h-100"><div class="small text-muted">Energy Saved (kWh)</div><div class="h4">234</div></div></div>
                <div class="col-md-4"><div class="p-3 bg-white rounded border h-100"><div class="small text-muted">Paperless Documents</div><div class="h4">5,680</div></div></div>
                <div class="col-md-4"><div class="p-3 bg-white rounded border h-100"><div class="small text-muted">Carbon Reduced (kg)</div><div class="h4">1,120</div></div></div>
              </div>
            </div></div>
          </div>
        </div>
      </div>
    </div>

    <div class="side-nav shadow-sm">
        <div class="p-3 border-bottom d-flex align-items-center">
            <i class="bi bi-mortarboard-fill fs-4 text-primary me-2"></i>
            <h5 class="mb-0">SCRMS Admin</h5>
        </div>
        <div class="p-3 border-bottom">
            <h6 class="mb-0">Administrator</h6>
            <small class="text-muted">System Control</small>
        </div>
        <nav class="mt-3">
            <a href="#overview" class="nav-link active" data-bs-toggle="tab"><i class="bi bi-speedometer2 me-2"></i>Overview</a>
            <a href="#users" class="nav-link" data-bs-toggle="tab"><i class="bi bi-people me-2"></i>Users</a>
            <a href="#resources" class="nav-link" data-bs-toggle="tab"><i class="bi bi-hdd me-2"></i>Resources</a>
            <a href="#maintenance" class="nav-link" data-bs-toggle="tab"><i class="bi bi-gear me-2"></i>Maintenance</a>
            <div class="mt-auto p-3">
                <a href="../login?logout=true" class="nav-link text-danger"><i class="bi bi-box-arrow-right"></i> Logout</a>
            </div>
        </nav>
    </div>

    <div class="main-content">
        <div class="tab-content">
            <div class="tab-pane fade show active" id="overview">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h4>System Administration</h4>
                    <button class="btn btn-primary d-md-none" id="toggleNav"><i class="bi bi-list"></i></button>
                </div>

                <div class="row g-4 mb-4">
                    <div class="col-md-3">
                        <div class="stat-card bg-primary text-white">
                            <h6>Total Students</h6>
                            <h3>150</h3>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="stat-card bg-success text-white">
                            <h6>Faculty Members</h6>
                            <h3>25</h3>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="stat-card bg-warning text-white">
                            <h6>Lab Equipment</h6>
                            <h3>15</h3>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="stat-card bg-danger text-white">
                            <h6>System Alerts</h6>
                            <h3>3</h3>
                        </div>
                    </div>
                </div>

                <div class="row g-4">
                    <div class="col-md-6">
                        <div class="card h-100">
                            <div class="card-body">
                                <h5>User Distribution</h5>
                                <canvas id="userChart" height="200"></canvas>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="card h-100">
                            <div class="card-body">
                                <h5>System Performance</h5>
                                <canvas id="performanceChart" height="200"></canvas>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="tab-pane fade" id="users">
                <h4>Manage Users</h4>
                <div class="floating-card mt-3"><div class="card-body">Add, edit or remove users and roles.</div></div>
            </div>

            <div class="tab-pane fade" id="resources">
                <h4>Resources</h4>
                <div class="floating-card mt-3"><div class="card-body">Lab usage, bookings, and inventory.</div></div>
            </div>

            <div class="tab-pane fade" id="maintenance">
                <h4>Maintenance</h4>
                <div class="row g-4 mt-3">
                    <div class="col-md-6">
                        <div class="floating-card ai-prediction">
                            <div class="card-body">
                                <h5>Equipment Maintenance Risk</h5>
                                <div id="maintenanceAlerts">Loading...</div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="floating-card">
                            <div class="card-body">
                                <h5>Maintenance Predictions</h5>
                                <div id="maintenanceChart"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Simple charts for Overview (modern UI)
        document.addEventListener('DOMContentLoaded', function(){
            const sysEl = document.getElementById('a_system_chart');
            if (sysEl) {
                new Chart(sysEl.getContext('2d'), { type:'line', data:{ labels:['Jan','Feb','Mar','Apr','May'], datasets:[{ label:'System Load %', data:[65,59,80,81,56], borderColor:'#2563eb', backgroundColor:'rgba(37,99,235,0.1)', tension:0.3, fill:true }] }, options:{ responsive:true, scales:{ y:{ beginAtZero:true, max:100 }}}});
            }
            const sesEl = document.getElementById('a_sessions_chart');
            if (sesEl) {
                new Chart(sesEl.getContext('2d'), { type:'bar', data:{ labels:['Mon','Tue','Wed','Thu','Fri'], datasets:[{ label:'Active Sessions', data:[420,380,460,490,450], backgroundColor:'#22c55e' }] }, options:{ responsive:true, plugins:{ legend:{ display:false }}}});
            }
        });
        // Admin UI wiring to backend APIs
        document.addEventListener('DOMContentLoaded', function(){
          const base = '${pageContext.request.contextPath}';

          async function fetchJson(url, opts){
            const res = await fetch(url, Object.assign({ credentials: 'include' }, opts));
            if (!res.ok) throw new Error('HTTP '+res.status);
            return res.json();
          }

          // USERS
          async function refreshUsers(){
            try{
              const data = await fetchJson(base + '/api/admin/users');
              const tab = document.querySelector('#a-users');
              const tbody = tab && tab.querySelector('tbody');
              if (!tbody) return;
              const rows = (data.users||[]).map(function(u){
                return '<tr>'+
                  '<td>'+u.id+'</td>'+
                  '<td>'+u.name+'</td>'+
                  '<td><span class="badge '+(u.role==='Student'?'bg-primary':(u.role==='Faculty'?'bg-secondary':'bg-dark'))+'">'+u.role+'</span></td>'+
                  '<td>'+u.email+'</td>'+
                  '<td><span class="badge '+(u.status==='Active'?'bg-success':'bg-secondary')+'">'+(u.status||'Active')+'</span></td>'+
                  '<td><div class="d-flex gap-2"><button class="btn btn-outline-secondary btn-sm js-edit-user" data-id="'+u.id+'">Edit</button><button class="btn btn-outline-danger btn-sm js-del-user" data-id="'+u.id+'">Delete</button></div></td>'+
                '</tr>';
              }).join('');
              tbody.innerHTML = rows || '<tr><td colspan="6" class="text-muted">No users yet</td></tr>';
            }catch(e){ console.error(e); }
          }

          document.querySelector('.js-add-user')?.addEventListener('click', async () => {
            const name = prompt('Full Name'); if (!name) return;
            const email = prompt('Email'); if (!email) return;
            const role = prompt('Role (Student/Faculty/Admin)','Student'); if (!role) return;
            const fd = new URLSearchParams({ name, email, role });
            try{
              const res = await fetch(base + '/api/admin/users', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body: fd.toString(), credentials:'include' });
              const text = await res.text();
              if (!res.ok){
                try{ const j = JSON.parse(text); alert('Failed to add user: ' + (j.message || j.error || res.status)); }catch{ alert('Failed to add user (HTTP '+res.status+'): '+ text); }
                return;
              }
              const data = JSON.parse(text);
              const u = data && data.user ? data.user : null;
              if (u){
                alert('User added. Login username: '+ (u.email || u.name));
                const tab = document.querySelector('#a-users');
                const tbody = tab && tab.querySelector('tbody');
                if (tbody){
                  const roleTitle = (u.role||'').toString();
                  const badge = (roleTitle==='Student'?'bg-primary':(roleTitle==='Faculty'?'bg-secondary':'bg-dark'));
                  const row = '<tr>'+
                    '<td>'+u.id+'</td>'+
                    '<td>'+u.name+'</td>'+
                    '<td><span class="badge '+badge+'">'+roleTitle+'</span></td>'+
                    '<td>'+(u.email||'')+'</td>'+
                    '<td><span class="badge bg-success">Active</span></td>'+
                    '<td><div class="d-flex gap-2"><button class="btn btn-outline-secondary btn-sm js-edit-user" data-id="'+u.id+'">Edit</button><button class="btn btn-outline-danger btn-sm js-del-user" data-id="'+u.id+'">Delete</button></div></td>'+
                  '</tr>';
                  tbody.insertAdjacentHTML('afterbegin', row);
                }
              }
              // Ensure full sync state
              refreshUsers();
            }catch(e){ alert('Failed to add user: ' + (e && e.message ? e.message : e)); }
          });

          document.getElementById('a-users')?.addEventListener('click', async (e) => {
            const btn = e.target.closest('.js-del-user'); if (!btn) return;
            const id = btn.getAttribute('data-id');
            if (!confirm('Delete user '+id+'?')) return;
            try{ await fetchJson(base + '/api/admin/users?id='+encodeURIComponent(id), { method:'DELETE' }); refreshUsers(); }catch(err){ alert('Delete failed'); }
          });

          // LABS
          async function refreshLabs(){
            try{
              const res = await fetch(base + '/api/admin/labs', { credentials:'include' });
              const text = await res.text();
              if (!res.ok){
                try{ const j = JSON.parse(text); alert('Failed to load labs: ' + (j.message || j.error || res.status)); }catch{ alert('Failed to load labs (HTTP '+res.status+'): ' + text); }
                return;
              }
              const data = JSON.parse(text);
              const tab = document.querySelector('#a-labs');
              const tbody = tab && tab.querySelector('tbody');
              if (!tbody) return;
              const rows = (data.labs||[]).map(function(l){
                return '<tr>'+
                  '<td>'+l.id+'</td><td>'+l.name+'</td><td>'+l.capacity+'</td><td>'+l.equipment+'</td>'+
                  '<td><span class="badge '+(l.status==='Available'?'bg-success':(l.status==='Occupied'?'bg-info':'bg-warning'))+'">'+l.status+'</span></td>'+
                  '<td><div class="d-flex gap-2"><button class="btn btn-outline-secondary btn-sm">Edit</button><button class="btn btn-outline-secondary btn-sm">Schedule</button></div></td>'+
                '</tr>';
              }).join('');
              tbody.innerHTML = rows || '<tr><td colspan="6" class="text-muted">No labs yet</td></tr>';
            }catch(e){ alert('Failed to load labs: ' + (e && e.message ? e.message : e)); }
          }

          document.querySelector('.js-add-lab')?.addEventListener('click', async () => {
            const name = prompt('Lab Name'); if (!name) return;
            const capacity = prompt('Capacity','60'); if (!capacity) return;
            const equipment = prompt('Equipment','Desktop PCs'); if (!equipment) return;
            const fd = new URLSearchParams({ name, capacity, equipment });
            try{
              const res = await fetch(base + '/api/admin/labs', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body: fd.toString(), credentials:'include' });
              const text = await res.text();
              if (!res.ok){
                try{ const j = JSON.parse(text); alert('Failed to add lab: ' + (j.message || j.error || res.status)); }catch{ alert('Failed to add lab (HTTP '+res.status+'): ' + text); }
                return;
              }
              const data = JSON.parse(text);
              const l = data && data.lab ? data.lab : null;
              if (l){
                const tab = document.querySelector('#a-labs');
                const tbody = tab && tab.querySelector('tbody');
                if (tbody){
                  const badge = (l.status==='Available'?'bg-success':(l.status==='Occupied'?'bg-info':'bg-warning'));
                  const row = '<tr>'+
                    '<td>'+l.id+'</td><td>'+l.name+'</td><td>'+l.capacity+'</td><td>'+l.equipment+'</td>'+
                    '<td><span class="badge '+badge+'">'+l.status+'</span></td>'+
                    '<td><div class="d-flex gap-2"><button class="btn btn-outline-secondary btn-sm">Edit</button><button class="btn btn-outline-secondary btn-sm">Schedule</button></div></td>'+
                  '</tr>';
                  tbody.insertAdjacentHTML('afterbegin', row);
                }
              }
              refreshLabs();
            }catch(e){ alert('Failed to add lab: ' + (e && e.message ? e.message : e)); }
          });

          // ANNOUNCEMENTS
          async function refreshAnnouncements(){
            try{
              const data = await fetchJson(base + '/api/admin/announcements');
              const tab = document.querySelector('#a-announce');
              const tbody = tab && tab.querySelector('tbody');
              if (!tbody) return;
              const rows = (data.announcements||[]).map(function(a){
                return '<tr>'+
                  '<td>'+a.title+'</td><td>'+a.date+'</td><td><span class="badge '+(a.priority==='High'?'bg-danger':'bg-secondary')+'">'+a.priority+'</span></td>'+
                  '<td><div class="d-flex gap-2"><button class="btn btn-outline-secondary btn-sm">Edit</button><button class="btn btn-outline-danger btn-sm js-del-ann" data-id="'+a.id+'">Delete</button></div></td>'+
                '</tr>';
              }).join('');
              tbody.innerHTML = rows || '<tr><td colspan="4" class="text-muted">No announcements yet</td></tr>';
            }catch(e){ console.error(e); }
          }

          document.querySelector('.js-publish-ann')?.addEventListener('click', async () => {
            const title = prompt('Title'); if (!title) return;
            const message = prompt('Message'); if (!message) return;
            const priority = prompt('Priority (Low/Medium/High)','Medium') || 'Medium';
            const fd = new URLSearchParams({ title, message, priority });
            try{ await fetchJson(base + '/api/admin/announcements', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body: fd.toString() }); refreshAnnouncements(); }catch(e){ alert('Publish failed'); }
          });

          document.getElementById('a-announce')?.addEventListener('click', async (e) => {
            const btn = e.target.closest('.js-del-ann'); if (!btn) return;
            const id = btn.getAttribute('data-id'); if (!confirm('Delete announcement '+id+'?')) return;
            try{ await fetchJson(base + '/api/admin/announcements?id='+encodeURIComponent(id), { method:'DELETE' }); refreshAnnouncements(); }catch(e2){ alert('Delete failed'); }
          });

          // MAINTENANCE
          async function refreshMaintenance(){
            try{
              const data = await fetchJson(base + '/api/admin/maintenance');
              const tab = document.querySelector('#a-maint');
              const tbody = tab && tab.querySelector('tbody');
              if (!tbody) return;
              const rows = (data.requests||[]).map(function(r){
                return '<tr>'+
                  '<td>'+r.id+'</td><td>'+r.lab+'</td><td>'+r.issue+'</td>'+
                  '<td><span class="badge '+(r.priority==='High'?'bg-danger':(r.priority==='Medium'?'bg-warning':'bg-secondary'))+'">'+r.priority+'</span></td>'+
                  '<td><span class="badge '+(r.status==='In Progress'?'bg-info':(r.status==='Resolved'?'bg-success':'bg-secondary'))+'">'+r.status+'</span></td>'+
                  '<td>'+r.date+'</td>'+
                  '<td><select class="form-select form-select-sm w-auto js-maint-status" data-id="'+r.id+'"><option '+(r.status==='In Progress'?'selected':'')+'>In Progress</option><option '+(r.status==='Resolved'?'selected':'')+'>Resolved</option><option '+(r.status==='Cancelled'?'selected':'')+'>Cancelled</option></select></td>'+
                '</tr>';
              }).join('');
              tbody.innerHTML = rows || '<tr><td colspan="7" class="text-muted">No requests</td></tr>';
            }catch(e){ console.error(e); }
          }

          document.getElementById('a-maint')?.addEventListener('change', async (e) => {
            const sel = e.target.closest('.js-maint-status'); if (!sel) return;
            const id = sel.getAttribute('data-id'); const status = sel.value;
            const fd = new URLSearchParams({ id, status });
            try{ await fetchJson(base + '/api/admin/maintenance', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body: fd.toString() }); refreshMaintenance(); }catch(err){ alert('Update failed'); }
          });

          // Refresh when Users tab is shown to ensure latest data
          document.querySelector('[data-bs-target="#a-users"]')?.addEventListener('shown.bs.tab', () => {
            refreshUsers();
          });
          // Refresh when Maintenance tab is shown to pull latest requests
          document.querySelector('[data-bs-target="#a-maint"]')?.addEventListener('shown.bs.tab', () => {
            refreshMaintenance();
          });
          // Initial loads
          refreshUsers();
          refreshLabs();
          refreshAnnouncements();
          refreshMaintenance();
        });
        document.addEventListener('DOMContentLoaded', function() {
            // User distribution chart
            const userCtx = document.getElementById('userChart');
            new Chart(userCtx, {
                type: 'doughnut',
                data: {
                    labels: ['Students', 'Faculty', 'Admins'],
                    datasets: [{ data: [150, 25, 5], backgroundColor: ['#0d6efd', '#198754', '#dc3545'] }]
                },
                options: { responsive: true }
            });

            // Performance chart
            const perfCtx = document.getElementById('performanceChart');
            new Chart(perfCtx, {
                type: 'line',
                data: { labels: ['Jan','Feb','Mar','Apr','May'], datasets:[{ label:'System Load %', data:[65,59,80,81,56], borderColor:'#0d6efd', tension:0.1 }] },
                options: { responsive:true, scales:{ y:{ beginAtZero:true, max:100 } } }
            });

            document.getElementById('toggleNav').addEventListener('click', function(){ document.querySelector('.side-nav').classList.toggle('show'); });

            // Fetch equipment list and compute maintenance risks per equipment
            fetch('${pageContext.request.contextPath}/api/equipment/list')
                .then(r => r.json())
                .then(list => {
                    const alertsContainer = document.getElementById('maintenanceAlerts');
                    if (!alertsContainer) return;
                    alertsContainer.innerHTML = '';

                    const labels = [];
                    const risks = [];

                    // For each equipment, call the predict endpoint using its telemetry values
                    const promises = list.map(eq => {
                        labels.push(eq.name);
                        const params = new URLSearchParams();
                        params.append('action','maintenance');
                        params.append('usageHours', eq.usageHours || 0);
                        params.append('errorCount', eq.errorCount || 0);
                        params.append('ageYears', eq.ageYears || 0);

                        return fetch('${pageContext.request.contextPath}/predict', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body: params.toString() })
                            .then(r => r.json())
                            .then(data => {
                                const risk = data && data.risk ? Math.round(data.risk) : 0;
                                risks.push(risk);

                                // highlight high-risk equipment
                                if (risk >= 70) {
                                    const div = document.createElement('div');
                                    div.className = 'alert alert-danger';
                                    div.innerHTML = '<strong>' + eq.name + '</strong> — Risk: ' + risk + '% — Status: ' + (eq.status || 'UNKNOWN');
                                    alertsContainer.appendChild(div);
                                } else if (risk >= 40) {
                                    const div = document.createElement('div');
                                    div.className = 'alert alert-warning';
                                    div.innerHTML = '<strong>' + eq.name + '</strong> — Risk: ' + risk + '%';
                                    alertsContainer.appendChild(div);
                                }
                            }).catch(err => { console.error('predict error', err); risks.push(0); });
                    });

                    Promise.all(promises).then(() => {
                        // Render maintenance chart
                        if (document.getElementById('maintenanceChart')) {
                            const opts = {
                                series: [{ name: 'Maintenance Risk', data: risks }],
                                chart: { type: 'bar', height: 300 },
                                xaxis: { categories: labels },
                                colors: ['#ef4444']
                            };
                            const chart = new ApexCharts(document.getElementById('maintenanceChart'), opts);
                            chart.render();
                        }
                    });
                }).catch(err => { console.error(err); var el = document.getElementById('maintenanceAlerts'); if (el) el.textContent = 'Error loading equipment list'; });
        });
    </script>
</body>
</html>
