import 'dart:math';
import 'dart:typed_data';

class AudioProcessor {
  // Noise gate - removes low-level background noise
  static List<double> applyNoiseGate(List<double> audioData, double threshold) {
    List<double> processed = List.from(audioData);
    
    for (int i = 0; i < processed.length; i++) {
      if (processed[i].abs() < threshold) {
        processed[i] = 0;
      }
    }
    
    return processed;
  }
  
  // Moving average smoothing - makes audio smoother
  static List<double> applySmoothing(List<double> audioData, int windowSize) {
    if (audioData.length < windowSize || windowSize < 2) return audioData;
    
    List<double> smoothed = List.from(audioData);
    
    for (int i = 0; i < audioData.length; i++) {
      double sum = 0;
      int count = 0;
      int halfWindow = windowSize ~/ 2;
      
      for (int j = -halfWindow; j <= halfWindow; j++) {
        int index = i + j;
        if (index >= 0 && index < audioData.length) {
          sum += audioData[index];
          count++;
        }
      }
      
      if (count > 0) {
        smoothed[i] = sum / count;
      }
    }
    
    return smoothed;
  }
  
  // Dynamic range compression - makes quiet sounds louder and loud sounds quieter
  static List<double> applyCompression(List<double> audioData, double ratio, double threshold) {
    List<double> processed = List.from(audioData);
    
    for (int i = 0; i < processed.length; i++) {
      double sample = processed[i];
      double absSample = sample.abs();
      
      if (absSample > threshold) {
        // Apply compression
        double compressed = threshold + (absSample - threshold) / ratio;
        processed[i] = sample.sign * compressed;
      }
    }
    
    return processed;
  }
  
  // Simple reverb effect - adds a bit of echo
  static List<double> applyReverb(List<double> audioData, double decay, int delaySamples) {
    if (audioData.length < delaySamples) return audioData;
    
    List<double> processed = List.from(audioData);
    
    for (int i = delaySamples; i < processed.length; i++) {
      // Add delayed signal with decay
      processed[i] = processed[i] + processed[i - delaySamples] * decay;
      // Normalize to prevent clipping
      processed[i] = processed[i].clamp(-1.0, 1.0);
    }
    
    return processed;
  }
  
  // High-pass filter - removes low frequency rumble
  static List<double> applyHighPassFilter(List<double> audioData, double cutoff) {
    // Simple high-pass filter implementation
    List<double> processed = List.from(audioData);
    double alpha = cutoff / (cutoff + 2 * 3.14159);
    
    double previousOutput = 0;
    double previousInput = 0;
    
    for (int i = 0; i < processed.length; i++) {
      double input = processed[i];
      double output = alpha * (previousOutput + input - previousInput);
      processed[i] = output;
      previousInput = input;
      previousOutput = output;
    }
    
    return processed;
  }
  
  // Complete audio enhancement pipeline
  static List<double> enhanceAudio(
    List<double> audioData, {
    double noiseThreshold = 0.02,
    int smoothFactor = 2,
    bool enableSmoothing = true,
    bool enableCompression = true,
    bool enableReverb = false,
    bool enableHighPass = true,
  }) {
    if (audioData.isEmpty) return audioData;
    
    List<double> processed = List.from(audioData);
    
    // Step 1: Apply noise gate
    processed = applyNoiseGate(processed, noiseThreshold);
    
    // Step 2: Apply high-pass filter to remove low-frequency noise
    if (enableHighPass) {
      processed = applyHighPassFilter(processed, 0.01);
    }
    
    // Step 3: Apply smoothing
    if (enableSmoothing && smoothFactor > 1) {
      processed = applySmoothing(processed, smoothFactor);
    }
    
    // Step 4: Apply compression for consistent volume
    if (enableCompression) {
      processed = applyCompression(processed, 3.0, 0.3);
    }
    
    // Step 5: Apply subtle reverb (optional)
    if (enableReverb) {
      processed = applyReverb(processed, 0.3, 50);
    }
    
    return processed;
  }
}