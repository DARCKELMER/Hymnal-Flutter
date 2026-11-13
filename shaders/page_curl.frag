// Doblez de página (como "Curl" de Google Play Books).
//
// La hoja (una imagen de la página) se enrolla sobre un cilindro de radio
// uRadius cuyo eje es la línea de doblez: pasa por uPoint y uDir apunta
// hacia el borde libre. Para cada punto de la pantalla se busca qué parte
// de la hoja se ve ahí, de arriba hacia abajo:
//   1. el reverso que ya pasó el cilindro (plano, encima de todo);
//   2. el cilindro: primero su mitad de arriba (reverso), luego la de
//      abajo (frente, más oscura al levantarse);
//   3. la hoja plana (frente).
// Donde la hoja ya no está, se ve la página de abajo con una sombra.
//
// La imagen viene premultiplicada; la salida también.
#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;     // tamaño de la hoja (dp)
uniform vec2 uOffset;   // esquina superior izquierda donde se dibuja
uniform vec2 uPoint;    // un punto de la línea de doblez
uniform vec2 uDir;      // normal unitaria hacia el borde libre
uniform float uRadius;  // radio del cilindro
uniform vec4 uPaper;    // color del reverso (sin premultiplicar)
uniform float uShadow;  // intensidad de la sombra (0–1)
uniform sampler2D uImage;

out vec4 fragColor;

const float PI = 3.14159265;

vec4 sampleAt(vec2 p) {
  if (p.x < 0.0 || p.y < 0.0 || p.x > uSize.x || p.y > uSize.y) {
    return vec4(0.0);
  }
  return texture(uImage, p / uSize);
}

// Reverso: papel con la letra en espejo, muy tenue (se transparenta).
vec4 back(vec4 front, float light) {
  vec3 rgb = front.a > 0.0 ? front.rgb / front.a : vec3(0.0);
  vec3 paper = mix(uPaper.rgb, rgb, 0.16) * light;
  float a = front.a * uPaper.a;
  return vec4(paper * a, a);
}

void main() {
  vec2 pos = FlutterFragCoord().xy - uOffset;
  float s = dot(pos - uPoint, uDir);
  float r = uRadius;
  vec4 color = vec4(0.0);
  bool hit = false;

  if (s < 0.0) {
    // 1. Reverso plano (dio la vuelta al cilindro).
    float t = PI * r - s;
    vec4 b = sampleAt(pos + uDir * (t - s));
    if (b.a > 0.0) {
      color = back(b, 0.97);
      hit = true;
    } else {
      // 3. Hoja plana; algo más oscura junto al doblez.
      vec4 f = sampleAt(pos);
      float near = 1.0 - smoothstep(0.0, r * 1.2, -s);
      color = f * (1.0 - 0.08 * near);
      hit = f.a > 0.0;
    }
  } else if (s <= r) {
    // 2. Cilindro.
    float th1 = asin(clamp(s / r, -1.0, 1.0));
    float th2 = PI - th1;
    vec4 b = sampleAt(pos + uDir * (r * th2 - s));
    if (b.a > 0.0) {
      // Mitad de arriba: reverso, con brillo hacia la cresta.
      color = back(b, 0.86 + 0.14 * sin(th2));
      hit = true;
    } else {
      vec4 f = sampleAt(pos + uDir * (r * th1 - s));
      // Mitad de abajo: frente que se levanta y recibe menos luz.
      color = f * (1.0 - 0.32 * (th1 / (PI * 0.5)));
      hit = f.a > 0.0;
    }
  }

  // Sombra sobre la página de abajo, junto al cilindro y solo donde
  // estaba la hoja.
  if (!hit && s > 0.0) {
    float d = max(s - r, 0.0);
    float fall = 1.0 - smoothstep(0.0, r * 1.6 + 24.0, d);
    float a = uShadow * fall * sampleAt(pos).a;
    color = vec4(0.0, 0.0, 0.0, a);
  }

  fragColor = color;
}
