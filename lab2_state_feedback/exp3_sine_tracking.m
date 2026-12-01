clc
% --- ΕΙΣΑΓΕΤΕ ΤΙΣ ΜΕΤΡΗΜΕΝΕΣ ΤΑΣΕΙΣ ΕΔΩ ---
V_7805 = 5.48;
Vref_arduino = 5;

%κέρδη για ωn = 4r/s
k1 = 5.7717; %1.0; κερδος θέσης
k2 = 3.1536; %0.5 κέρδος ταχύτητας
kr = 5.7717; %1.0 κερδος αναφορας

% Ορισμός της κυκλικής συχνότητας για το ημίτονο (Πείραμα 3)
w = pi/2; % >>????????

%% Code to clear arduino variable if necessary
% clear
% delete(instrfind({'Port'}, {'COM7'}));
 %a = arduino;
 %a = arduino('COM5'); % Βεβαιωθείτε ότι είναι η σωστή θύρα

%%
% OUTPUT ZERO CONTROL SIGNAL TO STOP MOTOR  %
analogWrite(a, 6, 0);
analogWrite(a, 9, 0);

% Initialize matrix to fill with information
positionData = [];
velocityData = [];
uData = [];
yrData = []; % Προστέθηκε για την αποθήκευση της μεταβαλλόμενης αναφοράς
timeData = [];

% Set initial time to zero
t=0;

% CLOSE ALL PREVIOUS FIGURES FROM SCREEN
close all

% WAIT A KEY TO PROCEED
disp(['Connect cable from Arduino to Input Power Amplifier and then press enter to start controller']);
pause()

% START CLOCK
tic
 
while(t<20)  
    % Set time to current time
	t = toc;
    
    % Υπολογισμός μεταβαλλόμενης αναφοράς για το Πείραμα 3 (Ημίτονο)
    y_r = 5 + 2 * sin(w * t);
    
    % Λήψη μετρήσεων από τους αισθητήρες
	velocity = analogRead(a, 3);
	position = analogRead(a, 5);

    % Υπολογισμός των καταστάσεων σε Volts
	theta = 3 * Vref_arduino * position / 1023;
	vtacho = 2 * (2 * velocity * Vref_arduino / 1023 - V_7805);

    % Υπολογισμός Σήματος Ελέγχου u (Γραμμική Ανάδραση Καταστάσεων)
	u = -k1 * theta - k2 * vtacho + kr * y_r;

    % Αποστολή του σήματος ελέγχου (PWM) στον ενισχυτή
	if u > 0
		analogWrite(a, 6, 0);
		analogWrite(a, 9, min(round(u / 2 * 255 / Vref_arduino), 255));
	else
		analogWrite(a, 9, 0);
		analogWrite(a, 6, min(round(-u / 2 * 255 / Vref_arduino), 255));
	end

	% Update matrices with information    
	timeData = [timeData t];
	positionData = [positionData theta];
	velocityData = [velocityData vtacho];
	uData = [uData u];
    yrData = [yrData y_r]; % Αποθήκευση της τρέχουσας επιθυμητής θέσης

end

% OUTPUT ZERO CONTROL SIGNAL TO STOP MOTOR  %
analogWrite(a, 6, 0);
analogWrite(a, 9, 0);

disp(['End of control Loop. Press enter to see diagramms']);
pause();

% Παρουσίαση των Διαγραμμάτων
figure(1)
plot(timeData, positionData, 'b', timeData, yrData, 'r--');
title(['Position Tracking (w = ', num2str(w), ' rad/s)'])
legend('Actual Position (theta)', 'Reference (y_r)');
xlabel('Time (s)'); ylabel('Voltage (V)');

figure(2)
plot(timeData, velocityData);
title('Velocity')
xlabel('Time (s)'); ylabel('Voltage (V)');

figure(3)
plot(timeData, uData);
title('Control Signal (u)')
xlabel('Time (s)'); ylabel('Voltage (V)');
