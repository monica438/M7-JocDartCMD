import 'dart:io';
import 'package:buscamines/juego.dart';

void main() {
  Juego juego = Juego();

  while (!juego.juegoTerminado) {
    juego.mostrarTablero();

    stdout.write('Escriu una comanda: ');
    String? comando = stdin.readLineSync();

    if (comando != null) {
      juego.procesarComando(comando);
    }
  }
}