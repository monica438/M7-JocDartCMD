import 'dart:math';
import 'dart:io';

import 'package:buscamines/casilla.dart';
import 'package:buscamines/constants.dart';

class Juego {
  List<List<Casilla>> tablero = [];

  bool mostrarTrampas = false;
  bool primeraJugada = true;
  bool juegoTerminado = false;

  int tiradas = 0;

  Juego() {
    crearTablero();
    colocarMinas();
    calcularNumeros();
  }

  void crearTablero() {
    tablero = List.generate(
      filas,
      (_) => List.generate(
        columnas,
        (_) => Casilla(),
      ),
    );
  }

  void colocarMinas() {
    colocarMinasZona(0, 2, 0, 4, 2);
    colocarMinasZona(0, 2, 5, 9, 2);
    colocarMinasZona(3, 5, 0, 4, 2);
    colocarMinasZona(3, 5, 5, 9, 2);
  }

  void colocarMinasZona(
    int filaInicio,
    int filaFin,
    int colInicio,
    int colFin,
    int cantidad,
  ) {
    Random random = Random();

    int colocadas = 0;

    while (colocadas < cantidad) {
      int fila =
          filaInicio + random.nextInt(filaFin - filaInicio + 1);

      int col =
          colInicio + random.nextInt(colFin - colInicio + 1);

      if (!tablero[fila][col].tieneMina) {
        tablero[fila][col].tieneMina = true;
        colocadas++;
      }
    }
  }

  void calcularNumeros() {
    for (int fila = 0; fila < filas; fila++) {
      for (int col = 0; col < columnas; col++) {
        tablero[fila][col].minasAlrededor =
            contarMinasAdyacentes(fila, col);
      }
    }
  }

  int contarMinasAdyacentes(int fila, int col) {
    int contador = 0;

    for (int df = -1; df <= 1; df++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (df == 0 && dc == 0) continue;

        int nuevaFila = fila + df;
        int nuevaCol = col + dc;

        if (estaDentro(nuevaFila, nuevaCol) &&
            tablero[nuevaFila][nuevaCol].tieneMina) {
          contador++;
        }
      }
    }

    return contador;
  }

  bool estaDentro(int fila, int col) {
    return fila >= 0 &&
        fila < filas &&
        col >= 0 &&
        col < columnas;
  }

  void mostrarTablero({
    bool mostrarMinasFinal = false,
  }) {
    print('');

    String cabecera = '  0123456789';

    if (mostrarTrampas && !mostrarMinasFinal) {
      cabecera += '      0123456789';
    }

    print(cabecera);

    for (int fila = 0; fila < filas; fila++) {
      String linea = letrasFilas[fila];

      for (int col = 0; col < columnas; col++) {
        linea += obtenerSimbolo(
          fila,
          col,
          mostrarMinasFinal,
        );
      }

      if (mostrarTrampas && !mostrarMinasFinal) {
        linea += '     ${letrasFilas[fila]}';

        for (int col = 0; col < columnas; col++) {
          linea += obtenerSimboloTrampa(fila, col);
        }
      }

      print(linea);
    }

    print('');
  }

  String obtenerSimbolo(
    int fila,
    int col,
    bool mostrarMinasFinal,
  ) {
    Casilla casilla = tablero[fila][col];

    if (mostrarMinasFinal && casilla.tieneMina) {
      return '*';
    }

    if (casilla.bandera) {
      return '#';
    }

    if (!casilla.descubierta) {
      return '·';
    }

    if (casilla.minasAlrededor == 0) {
      return ' ';
    }

    return casilla.minasAlrededor.toString();
  }

  String obtenerSimboloTrampa(int fila, int col) {
    Casilla casilla = tablero[fila][col];

    if (casilla.tieneMina) {
      return '*';
    }

    if (casilla.bandera) {
      return '#';
    }

    if (!casilla.descubierta) {
      return '·';
    }

    if (casilla.minasAlrededor == 0) {
      return ' ';
    }

    return casilla.minasAlrededor.toString();
  }

  Map<String, int>? convertirCoordenada(String texto) {
    texto = texto.toUpperCase().trim();

    if (texto.length < 2) {
      return null;
    }

    String letra = texto[0];

    String numeroTexto = texto.substring(1);

    int fila = letrasFilas.indexOf(letra);

    int? col = int.tryParse(numeroTexto);

    if (fila == -1 ||
        col == null ||
        col < 0 ||
        col >= columnas) {
      return null;
    }

    return {
      'fila': fila,
      'col': col,
    };
  }

  void procesarComando(String comando) {
    comando = comando.trim();

    if (comando.isEmpty) return;

    List<String> partes =
        comando.split(RegExp(r'\s+'));

    String primeraParte =
        partes[0].toLowerCase();

    if (primeraParte == 'help' ||
        primeraParte == 'ajuda') {
      mostrarAyuda();
      return;
    }

    if (primeraParte == 'cheat' ||
        primeraParte == 'trampes') {
      mostrarTrampas = !mostrarTrampas;
      return;
    }

    if (primeraParte == 'sortir' ||
        primeraParte == 'salir') {
      print('Adeu!');
      exit(0);
    }

    if (partes.length == 2) {
      String accion =
          partes[1].toLowerCase();

      if (accion == 'flag' ||
          accion == 'bandera') {
        alternarBandera(partes[0]);
        return;
      }
    }

    if (partes.length == 1) {
      jugarCasilla(partes[0]);
      return;
    }

    print('Comanda desconeguda.');
  }

  void alternarBandera(String texto) {
    Map<String, int>? coordenada =
        convertirCoordenada(texto);

    if (coordenada == null) {
      print('Coordenada incorrecta.');
      return;
    }

    int fila = coordenada['fila']!;
    int col = coordenada['col']!;

    Casilla casilla = tablero[fila][col];

    if (casilla.descubierta) {
      print(
          'No pots posar bandera aquí.');
      return;
    }

    casilla.bandera =
        !casilla.bandera;
  }

  void jugarCasilla(String texto) {
    Map<String, int>? coordenada =
        convertirCoordenada(texto);

    if (coordenada == null) {
      print('Coordenada incorrecta.');
      return;
    }

    int fila = coordenada['fila']!;
    int col = coordenada['col']!;

    bool explota = destaparCasilla(
      fila,
      col,
      primeraJugada,
      true,
    );

    primeraJugada = false;

    tiradas++;

    if (explota) {
      juegoTerminado = true;

      mostrarTablero(
        mostrarMinasFinal: true,
      );

      print('Has perdut!');
      print(
          'Número de tirades: $tiradas');
    }

    if (haGanado()) {
      juegoTerminado = true;

      mostrarTablero(
        mostrarMinasFinal: true,
      );

      print('Has guanyat!');
      print(
          'Número de tirades: $tiradas');
    }
  }

  bool destaparCasilla(
    int fila,
    int col,
    bool esPrimeraJugada,
    bool esJugadaUsuari,
  ) {
    if (!estaDentro(fila, col)) {
      return false;
    }

    Casilla casilla =
        tablero[fila][col];

    if (casilla.descubierta ||
        casilla.bandera) {
      return false;
    }

    if (casilla.tieneMina) {
      if (esPrimeraJugada) {
        moverMina(fila, col);
        calcularNumeros();
      } else if (esJugadaUsuari) {
        return true;
      } else {
        return false;
      }
    }

    casilla.descubierta = true;

    if (casilla.minasAlrededor == 0) {
      for (int df = -1;
          df <= 1;
          df++) {
        for (int dc = -1;
            dc <= 1;
            dc++) {
          if (df == 0 &&
              dc == 0) {
            continue;
          }

          destaparCasilla(
            fila + df,
            col + dc,
            false,
            false,
          );
        }
      }
    }

    return false;
  }

  void moverMina(
    int filaOriginal,
    int colOriginal,
  ) {
    tablero[filaOriginal][colOriginal]
        .tieneMina = false;

    Random random = Random();

    while (true) {
      int fila =
          random.nextInt(filas);

      int col =
          random.nextInt(columnas);

      if (!tablero[fila][col]
          .tieneMina) {
        tablero[fila][col]
            .tieneMina = true;

        break;
      }
    }
  }

  bool haGanado() {
    for (int fila = 0;
        fila < filas;
        fila++) {
      for (int col = 0;
          col < columnas;
          col++) {
        Casilla casilla =
            tablero[fila][col];

        if (!casilla.tieneMina &&
            !casilla.descubierta) {
          return false;
        }
      }
    }

    return true;
  }

  void mostrarAyuda() {
    print('''
Comandes disponibles:

B2
  Destapa la casella.

E1 flag
E1 bandera
  Posa o treu una bandera.

cheat
trampes
  Mostra o amaga trampes.

help
ajuda
  Mostra ajuda.

sortir
salir
  Tanca el joc.
''');
  }
}