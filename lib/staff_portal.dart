import 'package:flutter/material.dart';

import 'shared_api.dart';

const _staffNavy = Color(0xFF102B46);
const _staffGold = Color(0xFFFFB928);

class StaffPortalTab extends StatefulWidget {
  const StaffPortalTab({super.key});

  @override
  State<StaffPortalTab> createState() => _StaffPortalTabState();
}

class _StaffPortalTabState extends State<StaffPortalTab> {
  final SharedApiClient _api = SharedApiClient();
  final _username = TextEditingController();
  final _password = TextEditingController();
  Map<String, dynamic>? _user;
  SharedApiPage? _jobs;
  SharedApiPage? _quotes;
  SharedApiPage? _requests;
  bool _loading = false;
  String _error = '';
  String _jobsError = '';
  String _quotesError = '';
  String _requestsError = '';
  int _section = 0;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _api.dispose();
    super.dispose();
  }

  Future<void> _restoreSession() async {
    try {
      if (!await _api.hasSession()) return;
      final user = await _api.getStaffProfile();
      if (!mounted) return;
      setState(() => _user = user);
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _user = null;
      });
    }
  }

  Future<void> _login() async {
    if (_username.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Username aur password enter karein.');
      return;
    }
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final user = await _api.login(
        username: _username.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      setState(() {
        _user = user;
        _password.clear();
      });
      await _loadData();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = '';
      _jobsError = '';
      _quotesError = '';
      _requestsError = '';
    });
    try {
      try {
        final jobs = await _api.getJobs(perPage: 30);
        if (mounted) setState(() { _jobs = jobs; _jobsError = ''; });
      } catch (e) {
        if (mounted) setState(() => _jobsError = e.toString());
      }
      try {
        final quotes = await _api.getQuotes(perPage: 30);
        if (mounted) setState(() { _quotes = quotes; _quotesError = ''; });
      } catch (e) {
        if (mounted) setState(() => _quotesError = e.toString());
      }
      try {
        final requests = await _api.getCustomerRequests(perPage: 30);
        if (mounted) setState(() { _requests = requests; _requestsError = ''; });
      } catch (e) {
        if (mounted) setState(() => _requestsError = e.toString());
      }
      if (mounted && _jobs == null && _quotes == null && _requests == null) {
        setState(() => _error = 'Aap ke staff account ko in records ko read karne ki permission nahi hai.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      await _api.logout();
      if (!mounted) return;
      setState(() {
        _user = null;
        _jobs = null;
        _quotes = null;
        _requests = null;
        _jobsError = '';
        _quotesError = '';
        _requestsError = '';
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _value(Map<String, dynamic> row, String key, [String fallback = '—']) {
    final value = row[key];
    if (value == null || value.toString().trim().isEmpty) return fallback;
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Portal'),
        actions: [
          if (_user != null)
            IconButton(
              tooltip: 'Refresh',
              onPressed: _loading ? null : _loadData,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: _user == null ? _loginView() : _dashboardView(),
    );
  }

  Widget _loginView() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 28),
        const Icon(Icons.admin_panel_settings, size: 70, color: _staffNavy),
        const SizedBox(height: 14),
        const Text(
          'Staff Login',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: _staffNavy),
        ),
        const SizedBox(height: 8),
        const Text(
          'Mehran Solar Service ke authorized staff ke liye. Website wala WordPress staff username aur password use karein.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54, height: 1.45),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _username,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'Username ya email',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _password,
          obscureText: true,
          onSubmitted: (_) => _loading ? null : _login(),
          decoration: const InputDecoration(
            labelText: 'Password',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.lock_outline),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _loading ? null : _login,
          style: FilledButton.styleFrom(
            backgroundColor: _staffNavy,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: _loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Secure Staff Login'),
        ),
        const SizedBox(height: 12),
        _message(),
      ],
    );
  }

  Widget _dashboardView() {
    final roles = (_user?['roles'] is List) ? (_user!['roles'] as List).join(', ') : 'Staff';
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: _staffNavy,
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: _staffGold,
                foregroundColor: _staffNavy,
                child: Icon(Icons.person),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _value(_user ?? {}, 'display_name', 'Staff'),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    Text(roles, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Logout',
                onPressed: _loading ? null : _logout,
                color: Colors.white,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Repair Jobs'), icon: Icon(Icons.build)),
              ButtonSegment(value: 1, label: Text('Quotes'), icon: Icon(Icons.request_quote)),
              ButtonSegment(value: 2, label: Text('Requests'), icon: Icon(Icons.assignment_outlined)),
            ],
            selected: {_section},
            onSelectionChanged: (selection) => setState(() => _section = selection.first),
          ),
        ),
        if (_loading) const LinearProgressIndicator(),
        _message(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: _section == 0 ? _jobsList() : (_section == 1 ? _quotesList() : _requestsList()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          child: Text(
            'Read-only shared records · Live website database se load hotay hain.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _message() {
    if (_error.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Text(_error, style: TextStyle(color: Colors.red.shade800)),
    );
  }

  Widget _jobsList() {
    final items = _jobs?.items ?? const <Map<String, dynamic>>[];
    if (_jobsError.isNotEmpty && items.isEmpty) {
      return ListView(children: [const SizedBox(height: 60), Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(_jobsError, textAlign: TextAlign.center)))]);
    }
    if (items.isEmpty && !_loading) {
      return ListView(children: const [SizedBox(height: 90), Center(child: Text('Koi repair job record nahi mila.'))]);
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final job = items[index];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFFFF0CE), child: Icon(Icons.build, color: _staffNavy)),
            title: Text(_value(job, 'job_number', 'Job')),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                '${_value(job, 'customer_name')} · ${_value(job, 'customer_phone')}\n'
                '${_value(job, 'device_type')} · ${_value(job, 'brand_model')}\n'
                'Fault: ${_value(job, 'problem')}',
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.circle, size: 9, color: _staffGold),
                const SizedBox(height: 4),
                Text(_value(job, 'status'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  Widget _requestsList() {
    final items = _requests?.items ?? const <Map<String, dynamic>>[];
    if (_requestsError.isNotEmpty && items.isEmpty) {
      return ListView(children: [const SizedBox(height: 60), Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(_requestsError, textAlign: TextAlign.center)))]);
    }
    if (items.isEmpty && !_loading) {
      return ListView(children: const [SizedBox(height: 90), Center(child: Text('Koi customer service request nahi mila.'))]);
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final request = items[index];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFFFF0CE), child: Icon(Icons.assignment_outlined, color: _staffNavy)),
            title: Text('Request #${_value(request, 'id')} · ${_value(request, 'status')}'),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                '${_value(request, 'customer_name')} · ${_value(request, 'customer_phone')}\n'
                '${_value(request, 'device_type')} / ${_value(request, 'brand_model')}\n'
                'Problem: ${_value(request, 'problem')}',
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  Widget _quotesList() {
    final items = _quotes?.items ?? const <Map<String, dynamic>>[];
    if (_quotesError.isNotEmpty && items.isEmpty) {
      return ListView(children: [const SizedBox(height: 60), Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(_quotesError, textAlign: TextAlign.center)))]);
    }
    if (items.isEmpty && !_loading) {
      return ListView(children: const [SizedBox(height: 90), Center(child: Text('Koi quotation record nahi mila.'))]);
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final quote = items[index];
        final amount = quote['estimated_total'];
        final amountText = amount == null ? '—' : 'Rs ${amount.toString()}';
        return Card(
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFFFF0CE), child: Icon(Icons.request_quote, color: _staffNavy)),
            title: Text(_value(quote, 'quote_number', 'Quotation')),
            subtitle: Text(
              '${_value(quote, 'customer_name')} · ${_value(quote, 'phone')}\n'
              '${_value(quote, 'system_type')} · ${_value(quote, 'capacity_kw')} kW',
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(amountText, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(_value(quote, 'status'), style: const TextStyle(fontSize: 10)),
              ],
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
