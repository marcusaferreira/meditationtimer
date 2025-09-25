import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meditation Timer',
      theme: ThemeData(
        primarySwatch: Colors.grey,
        fontFamily: 'Inter',
      ),
      // A tela inicial agora é a de seleção de modo
      home: const ModeSelectionPage(),
    );
  }
}

class ModeSelectionPage extends StatelessWidget{
  const ModeSelectionPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meditação'),
        backgroundColor: Colors.grey,
      ),
      body: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black12, Colors.grey],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ZazenTimerPage(title: 'Zazen',)),
                  );
                },
                icon: const Icon(Icons.timer),
                label: const Text('Zazen'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  textStyle: const TextStyle(fontSize: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  backgroundColor: Colors.orange,
                  elevation: 5,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ZazenKinhinZazenTimerPage(title: 'Zazen + Kinhin + Zazen',)),
                  );
                },
                icon: const Icon(Icons.layers),
                label: const Text('Zazen + Kinhin'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  textStyle: const TextStyle(fontSize: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  backgroundColor: Colors.deepOrange,
                  elevation: 5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ZazenTimerPage extends StatefulWidget {
  const ZazenTimerPage({super.key, required this.title});

  final String title;

  @override
  State<ZazenTimerPage> createState() => _ZazenTimerPageState();
}

class _ZazenTimerPageState extends State<ZazenTimerPage> {
  Timer? _timer;
  int _totalSeconds = 0;
  bool _isPaused = false;
  bool _isStarted = false;

  // Instance do audioplayer para tocar o som
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Lista de opções de tempo em minutos
  final List<int> _timeOptions = [
    1,
    5,
    10,
    15,
    20,
    25,
    30,
    35,
    40,
    45,
    50,
    55,
    60,
  ];
  int _selectedMinutes = 5;

  @override
  void initState() {
    super.initState();
    // Inicializa o total de segundos com o valor padrão de minutos
    _totalSeconds = _selectedMinutes * 60;
  }

  // Função para tocar o som de início
  void _playStartSound() {
    // Certifique-se de que o arquivo de som está na pasta 'assets' e declarado no pubspec.yaml
    _audioPlayer.play(AssetSource('big-bellburmese-initial.mp3'));
  }

  // Função para tocar o som de ao final do timer
  void _playEndSound() {
    // Certifique-se de que o arquivo de som está na pasta 'assets' e declarado no pubspec.yaml
    _audioPlayer.play(AssetSource('big-bellburmese-end.mp3'));
  }

  void _startTimer() {
    // Se o timer já estiver rodando, não faz nada
    if (_timer != null && _timer!.isActive) return;

    // Toca o som de início
    if (!_isPaused) {
      _playStartSound();
    }

    // Se estiver pausado, apenas continua
    if (_isPaused) {
      setState(() {
        _isPaused = false;
        _isStarted = true;
      });
    } else {
      // Inicia um novo timer
      setState(() {
        _totalSeconds = _selectedMinutes * 60;
        _isStarted = true;
      });
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_totalSeconds <= 0) {
        _resetTimer();
        _playEndSound();
      } else {
        setState(() {
          _totalSeconds--;
        });
      }
    });
  }

  void _pauseTimer() {
    if (_timer != null) {
      _timer!.cancel();
      setState(() {
        _isPaused = true;
        _isStarted = false;
      });
    }
  }

  void _resetTimer() {
    if (_timer != null) {
      _timer!.cancel();
    }
    setState(() {
      _totalSeconds = _selectedMinutes * 60;
      _isPaused = false;
      _isStarted = false;
    });
  }

  // Formata o tempo restante para exibir como MM:SS
  String _formatTime(int totalSeconds) {
    int minutes = (totalSeconds / 60).truncate();
    int seconds = totalSeconds % 60;
    String minutesStr = (minutes < 10) ? '0$minutes' : '$minutes';
    String secondsStr = (seconds < 10) ? '0$seconds' : '$seconds';
    return '$minutesStr:$secondsStr';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zazen'),
        backgroundColor: Colors.grey,
      ),
      body: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Colors.grey],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Defina o Tempo para o Zazen',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 20),

              // Dropdown para seleção do tempo
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: DropdownButton<int>(
                  value: _selectedMinutes,
                  icon: const Icon(
                    Icons.arrow_drop_down,
                    color: Colors.blueAccent,
                  ),
                  underline: const SizedBox(),
                  elevation: 16,
                  style: const TextStyle(color: Colors.black87, fontSize: 18),
                  items:
                      _timeOptions.map<DropdownMenuItem<int>>((int value) {
                        return DropdownMenuItem<int>(
                          value: value,
                          child: Text('$value minutos'),
                        );
                      }).toList(),
                  onChanged: (int? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedMinutes = newValue;
                        _resetTimer();
                      });
                    }
                  },
                ),
              ),

              const SizedBox(height: 50),

              // Texto da contagem regressiva
              Text(
                _formatTime(_totalSeconds),
                style: const TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 10.0,
                      color: Colors.black45,
                      offset: Offset(2.0, 2.0),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 50),

              // Botões de controle
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isStarted && !_isPaused ? null : _startTimer,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(_isPaused ? 'Continuar' : 'Iniciar'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      backgroundColor:
                          _isStarted && !_isPaused ? Colors.grey : Colors.green,
                      elevation: 5,
                    ),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton.icon(
                    onPressed: _isStarted && !_isPaused ? _pauseTimer : null,
                    icon: const Icon(Icons.pause),
                    label: const Text('Pausar'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      backgroundColor:
                          _isStarted && !_isPaused
                              ? Colors.orange
                              : Colors.grey,
                      elevation: 5,
                    ),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton.icon(
                    onPressed: _resetTimer,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reiniciar'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      backgroundColor: Colors.blue,
                      elevation: 5,
                    ),
                  )
                ],
              ),
            ],
          ),
        ),
      )
    );
  }
}

class ZazenKinhinZazenTimerPage extends StatefulWidget {
  const ZazenKinhinZazenTimerPage({super.key, required this.title});

  final String title;

  @override
  State<ZazenKinhinZazenTimerPage> createState() => _ZazenKinhinZazenTimerPageState();
}

class _ZazenKinhinZazenTimerPageState extends State<ZazenKinhinZazenTimerPage> {
  Timer? _timer;
  int _totalSeconds = 0;
  bool _isPaused = false;
  bool _isStarted = false;
  int _currentStage = 0; // 0, 1, 2

  final AudioPlayer _audioPlayer = AudioPlayer();

  final List<int> _timeOptions = [5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60];
  List<int> _selectedMinutes = [10, 5, 20]; // Tempos padrão para as 3 sessões

  @override
  void initState() {
    super.initState();
    _totalSeconds = _selectedMinutes[_currentStage] * 60;
  }

  void _playStartSound() {
    _audioPlayer.play(AssetSource('big-bellburmese-initial.mp3'));
  }

  void _startTimer() {
    if (_timer != null && _timer!.isActive) return;

    if (!_isPaused) {
      _playStartSound();
    }

    setState(() {
      _isPaused = false;
      _isStarted = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_totalSeconds <= 0) {
        if (_currentStage < 2) {
          setState(() {
            _currentStage++;
            _totalSeconds = _selectedMinutes[_currentStage] * 60;
          });
          _playStartSound(); // Toca o som para o início de cada nova sessão
        } else {
          _resetTimer();
        }
      } else {
        setState(() {
          _totalSeconds--;
        });
      }
    });
  }

  void _pauseTimer() {
    if (_timer != null) {
      _timer!.cancel();
      setState(() {
        _isPaused = true;
        _isStarted = false;
      });
    }
  }

  void _resetTimer() {
    if (_timer != null) {
      _timer!.cancel();
    }
    setState(() {
      _currentStage = 0;
      _totalSeconds = _selectedMinutes[_currentStage] * 60;
      _isPaused = false;
      _isStarted = false;
    });
  }

  String _formatTime(int totalSeconds) {
    int minutes = (totalSeconds / 60).truncate();
    int seconds = totalSeconds % 60;
    String minutesStr = (minutes < 10) ? '0$minutes' : '$minutes';
    String secondsStr = (seconds < 10) ? '0$seconds' : '$seconds';
    return '$minutesStr:$secondsStr';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Widget _buildTimeSelector(int index) {
    return Column(
      children: [
        Text(
          'Sessão ${index + 1}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: _currentStage == index && _isStarted ? FontWeight.bold : FontWeight.normal,
            color: _currentStage == index && _isStarted ? Colors.amberAccent : Colors.white,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: DropdownButton<int>(
            value: _selectedMinutes[index],
            icon: const Icon(Icons.arrow_drop_down, color: Colors.blueAccent),
            underline: const SizedBox(),
            elevation: 16,
            style: const TextStyle(color: Colors.black87, fontSize: 14),
            items: _timeOptions.map<DropdownMenuItem<int>>((int value) {
              return DropdownMenuItem<int>(
                value: value,
                child: Text('$value min'),
              );
            }).toList(),
            onChanged: _isStarted ? null : (int? newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedMinutes[index] = newValue;
                  _resetTimer();
                });
              }
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zazen + Kinhin + Zazen'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.lightBlueAccent],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text(
                'Sessões de Contagem',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),

              // Seletores de tempo para as 3 sessões
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildTimeSelector(0),
                  _buildTimeSelector(1),
                  _buildTimeSelector(2),
                ],
              ),

              const SizedBox(height: 50),

              Text(
                _formatTime(_totalSeconds),
                style: const TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 10.0,
                      color: Colors.black45,
                      offset: Offset(2.0, 2.0),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Text(
                'Sessão ${_currentStage + 1} de 3',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: Colors.white70,
                ),
              ),

              const SizedBox(height: 50),

              // Botões de controle
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isStarted && !_isPaused ? null : _startTimer,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(_isPaused ? 'Continuar' : 'Iniciar'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      backgroundColor: _isStarted && !_isPaused ? Colors.grey : Colors.green,
                      elevation: 5,
                    ),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton.icon(
                    onPressed: _isStarted && !_isPaused ? _pauseTimer : null,
                    icon: const Icon(Icons.pause),
                    label: const Text('Pausar'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      backgroundColor: _isStarted && !_isPaused ? Colors.orange : Colors.grey,
                      elevation: 5,
                    ),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton.icon(
                    onPressed: _resetTimer,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reiniciar'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      backgroundColor: Colors.blue,
                      elevation: 5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
