final _values = <String, String>{};

String? readLocal(String key) => _values[key];

void writeLocal(String key, String? value) =>
    value == null ? _values.remove(key) : _values[key] = value;
