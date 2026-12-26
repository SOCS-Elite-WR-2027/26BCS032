import '../models/guide.dart';

class GuideRepository {
  static const List<MaintenanceGuide> guides = [
    MaintenanceGuide(
      id: 'wiper_blades',
      category: GuideCategory.wiperBlades,
      title: 'Wiper Blade Replacement Awareness',
      shortDescription:
          'Learn how to identify worn wiper blades, check fitment, and understand safe replacement basics.',
      overview:
          'Wiper blades are a visibility-critical wear item. This educational guide helps you understand when blades may need attention, how to confirm vehicle-specific fitment, and what safety precautions matter. Exact blade size, attachment type, and replacement steps vary by vehicle — always confirm using your owner manual.',
      difficulty: Difficulty.easy,
      estimatedTime: '10–20 min (varies by vehicle)',
      tools: [
        GuideTool('Replacement wiper blades (correct size for your vehicle)'),
        GuideTool('Owner manual / fitment guide'),
        GuideTool('Soft cloth or towel (to protect windshield)'),
        GuideTool('Glass cleaner (optional)'),
        GuideTool('Work gloves', isProtective: true),
        GuideTool('Eye protection', isProtective: true),
      ],
      prerequisites: [
        'Vehicle is parked on a level surface with parking brake engaged.',
        'Ignition is off and wipers are in the service/park position per your manual.',
        'You have confirmed the correct blade size and attachment type for your exact vehicle.',
        'You have read the wiper section of your owner manual.',
      ],
      safetyChecklist: [
        'Windshield is protected (place a towel on glass under the arm).',
        'Wiper arm is supported — never let it snap back onto the glass.',
        'Hands/fingers are clear of the arm pivot area.',
        'Work area is well lit and stable.',
      ],
      criticalWarnings: [
        'WARNING: Wiper arms are spring-loaded. If released, they can snap back and crack the windshield or cause injury.',
        'WARNING: Do not force an attachment that does not match. Incorrect fitment can cause wiper failure while driving.',
        'If your vehicle has a special service mode or hidden wiper park position, follow the owner manual — do not pry arms up against resistance.',
      ],
      steps: [
        GuideStep(
          title: 'Confirm the right blades',
          instruction:
              'Check your owner manual or a trusted fitment guide for the correct blade lengths and attachment type for your exact year/make/model. Wiper sizes can differ between driver and passenger sides and rear windows.',
          caution: 'Do not assume blades are universal.',
        ),
        GuideStep(
          title: 'Prepare the windshield',
          instruction:
              'Turn ignition off. Place a folded towel on the windshield beneath the wiper arm to protect the glass if the arm springs back.',
          caution: 'Keep the arm supported at all times when lifted.',
        ),
        GuideStep(
          title: 'Lift the arm gently (if manual allows)',
          instruction:
              'Following your owner manual, gently lift the wiper arm away from the glass only if your vehicle allows it. Some vehicles require a wiper service mode.',
          caution: 'Stop if you feel resistance — consult the manual.',
        ),
        GuideStep(
          title: 'Understand the attachment',
          instruction:
              'Identify the connector type (hook, pin, bayonet, etc.) by looking at the existing blade. Compare with the new blade’s adapter instructions. This guide is educational — follow the blade manufacturer instructions that match your connector.',
        ),
        GuideStep(
          title: 'Remove and replace (per manufacturer instructions)',
          instruction:
              'Remove the old blade using the method specified for your connector. Attach the new blade until it clicks/locks as designed. Tug gently to confirm it is locked.',
          caution: 'Never let go of the bare arm.',
        ),
        GuideStep(
          title: 'Lower arm and test safely',
          instruction:
              'Lower the arm gently onto the windshield. Remove the towel. Test with washer fluid in a safe location to confirm proper contact and no streaking/noise.',
          caution: 'Do not test on a dry windshield repeatedly.',
        ),
      ],
      sources: [
        SourceReference(
          name: 'Vehicle Owner Manual (manufacturer-specific)',
          applicableTo: 'Your exact vehicle make/model/year',
          revisionDate: 'Always use the manual supplied with your vehicle',
          urlNote: 'Check manufacturer owner portal for your region/model.',
        ),
        SourceReference(
          name: 'AA — How to change windscreen wipers (general guidance)',
          applicableTo: 'General educational reference (UK)',
          revisionDate: 'Accessed 2026-12-21',
          urlNote: 'https://www.theaa.com/driving-advice',
        ),
      ],
      verificationStatus: VerificationStatus.demoOnly,
      demoLabel:
          'DEMO/EDUCATIONAL: General guidance only. Blade size, arm type, and service mode are vehicle-specific. Follow your owner manual.',
      supportsArDemo: true,
      professionalHelpNote:
          'If the arm is stuck, uses an unfamiliar connector, or your vehicle requires a special service mode you cannot confirm, visit a professional or dealer.',
    ),
    MaintenanceGuide(
      id: 'coolant_awareness',
      category: GuideCategory.coolant,
      title: 'Coolant System Awareness',
      shortDescription:
          'Understand the cooling system, identify the reservoir, and learn critical safety rules around coolant.',
      overview:
          'The cooling system keeps the engine at a safe operating temperature. This guide is for awareness and inspection only. Coolant type and procedures are highly vehicle-specific. NEVER open a hot cooling system — pressurized hot coolant can cause severe burns.',
      difficulty: Difficulty.moderate,
      estimatedTime: null,
      tools: [
        GuideTool('Owner manual'),
        GuideTool('Flashlight'),
        GuideTool('Clean rag/paper towel'),
        GuideTool('Safety glasses', isProtective: true),
        GuideTool('Heat-resistant gloves (only when engine is cold)', isProtective: true),
      ],
      prerequisites: [
        'Engine is completely cold (ideally parked for several hours).',
        'Vehicle is on level ground with parking brake on.',
        'You can locate the coolant reservoir using the owner manual.',
        'You know the correct coolant specification for your vehicle (from manual) — do not guess.',
      ],
      safetyChecklist: [
        'Confirm engine is cold to the touch before approaching the engine bay.',
        'Do not place hands near fans or belts.',
        'Wear eye protection when inspecting under the hood.',
        'Keep children and pets away from coolant (toxic).',
      ],
      criticalWarnings: [
        'DANGER: NEVER open a radiator cap or pressurized coolant cap when the engine is hot or warm. Scalding coolant/steam can cause severe burns.',
        'WARNING: Coolant is toxic to people and animals. Clean spills immediately and store safely.',
        'WARNING: Mixing wrong coolant types can damage the engine. Use only the specification listed in your owner manual.',
        'If you see leaks, overheating, or the temperature warning light, stop safely and seek professional service.',
      ],
      steps: [
        GuideStep(
          title: 'Understand the cooling system (overview)',
          instruction:
              'The system typically includes a radiator, coolant reservoir/expansion tank, hoses, water pump, and thermostat. The reservoir lets you check level without opening the radiator (on many vehicles).',
        ),
        GuideStep(
          title: 'Locate the coolant reservoir',
          instruction:
              'With the engine OFF and COLD, open the hood and locate the translucent coolant reservoir. Use your owner manual to confirm the correct tank — some vehicles also have other fluid reservoirs that look similar.',
          caution: 'Do not guess. If unsure, stop and consult the manual/dealer.',
        ),
        GuideStep(
          title: 'Check the level visually',
          instruction:
              'Look at the MIN/MAX or COLD/FULL marks on the reservoir. The level should be between the marks when cold. Do not open the cap to check unless your manual explicitly instructs you to and the engine is cold.',
          caution: 'Never open a hot system.',
        ),
        GuideStep(
          title: 'Identify warning signs',
          instruction:
              'Warning signs include: temperature gauge rising, sweet smell, visible puddles under the car, steam, or a dashboard coolant/temperature warning. Treat these as serious.',
          caution: 'Overheating can cause severe engine damage.',
        ),
        GuideStep(
          title: 'Know when to get professional help',
          instruction:
              'For leaks, overheating, repeated low coolant, milky oil, or unknown coolant type, contact a qualified mechanic. Topping up with the wrong coolant or ignoring leaks can cause major damage.',
        ),
      ],
      sources: [
        SourceReference(
          name: 'Vehicle Owner Manual (manufacturer-specific)',
          applicableTo: 'Your exact vehicle make/model/year',
          revisionDate: 'Always use the manual supplied with your vehicle',
        ),
        SourceReference(
          name: 'NHTSA — Vehicle Maintenance & Safety (general)',
          applicableTo: 'General safety awareness (US)',
          revisionDate: 'Accessed 2026-12-21',
          urlNote: 'https://www.nhtsa.gov/road-safety',
        ),
      ],
      verificationStatus: VerificationStatus.demoOnly,
      demoLabel:
          'DEMO/EDUCATIONAL: Awareness only. Coolant specification and procedures are vehicle-specific. Never open a hot system.',
      supportsArDemo: true,
      professionalHelpNote:
          'Seek professional service for leaks, overheating, or if you do not know the correct coolant specification for your vehicle.',
    ),
    MaintenanceGuide(
      id: 'bulb_identification',
      category: GuideCategory.bulbs,
      title: 'Vehicle Bulb Identification & Awareness',
      shortDescription:
          'Learn how to identify bulb types, check manual guidance, and understand safe handling basics.',
      overview:
          'Exterior and interior bulbs vary widely by vehicle. This guide helps you identify what bulb you have, where to find approved replacements in the owner manual, and key safety precautions. Some systems (HID, sealed LED units, high-voltage assemblies) are not DIY-safe and should be handled by professionals.',
      difficulty: Difficulty.moderate,
      estimatedTime: null,
      tools: [
        GuideTool('Owner manual'),
        GuideTool('Replacement bulb (approved type for your vehicle)'),
        GuideTool('Screwdriver/trim tool (only if manual specifies)'),
        GuideTool('Clean gloves or tissue (to avoid touching glass)'),
        GuideTool('Safety glasses', isProtective: true),
        GuideTool('Nitrile/clean gloves', isProtective: true),
      ],
      prerequisites: [
        'Vehicle is parked safely, ignition off, lights off, and keys removed.',
        'Bulbs/lights have cooled down before handling.',
        'You have identified the correct bulb type from the owner manual.',
        'You have confirmed access steps in the owner manual for your vehicle.',
      ],
      safetyChecklist: [
        'Power is off and lights are cool.',
        'Correct replacement bulb type confirmed in manual.',
        'Work surface is stable; hood/boot is securely supported if open.',
        'Do not touch halogen glass with bare fingers (oils can shorten life).',
      ],
      criticalWarnings: [
        'WARNING: Do not attempt DIY replacement on HID/xenon systems, sealed LED headlight units, or any high-voltage lighting assembly. Risk of electric shock and damage.',
        'WARNING: Replace bulbs with the approved type/rating only. Incorrect bulbs can impair visibility or overheat housings.',
        'Disconnecting power may be required on some vehicles — follow the manual. When in doubt, use a professional.',
      ],
      steps: [
        GuideStep(
          title: 'Identify the failed bulb',
          instruction:
              'Check which light is not working (headlight, brake, indicator, reverse, interior). Use a safe reflection or ask someone to help check brake lights.',
        ),
        GuideStep(
          title: 'Confirm the approved bulb type',
          instruction:
              'Look up the exact bulb specification in your owner manual or manufacturer service information. Note wattage/type code. Do not substitute based on appearance alone.',
          caution: 'Fitment and access differ by model/year.',
        ),
        GuideStep(
          title: 'Check if DIY is appropriate',
          instruction:
              'If the manual shows simple access and the system is a standard halogen/replaceable bulb, you may proceed with the manual’s steps. If it is HID, sealed LED, or requires bumper/complex disassembly, stop and book professional service.',
          caution: 'When in doubt, do not proceed.',
        ),
        GuideStep(
          title: 'Follow the manual’s access steps',
          instruction:
              'Use the owner manual instructions to access the bulb holder. Keep screws/clips organized. Avoid forcing connectors.',
        ),
        GuideStep(
          title: 'Replace and test',
          instruction:
              'Install the correct bulb without touching the glass, secure the holder, and test the light function before fully reassembling if the manual allows.',
        ),
      ],
      sources: [
        SourceReference(
          name: 'Vehicle Owner Manual (manufacturer-specific)',
          applicableTo: 'Your exact vehicle make/model/year',
          revisionDate: 'Always use the manual supplied with your vehicle',
        ),
        SourceReference(
          name: 'AA — Car bulb checks (general guidance)',
          applicableTo: 'General educational reference (UK)',
          revisionDate: 'Accessed 2026-12-21',
          urlNote: 'https://www.theaa.com/driving-advice',
        ),
      ],
      verificationStatus: VerificationStatus.demoOnly,
      demoLabel:
          'DEMO/EDUCATIONAL: Bulb type and access are vehicle-specific. HID/sealed LED/high-voltage systems are not DIY.',
      supportsArDemo: true,
      professionalHelpNote:
          'Use a qualified technician for HID/xenon, sealed LED units, high-voltage systems, or complex access requiring bumper removal.',
    ),
    MaintenanceGuide(
      id: 'battery_awareness',
      category: GuideCategory.battery,
      title: 'Car Battery Awareness & Safety',
      shortDescription:
          'Learn battery basics, warning signs, and safety checks — without risky jump-start procedures.',
      overview:
          'A car battery provides the power to start the engine and run electronics. This guide focuses on awareness, safe identification, and knowing when to get help. It does NOT provide jump-starting or terminal-connection procedures, which can be dangerous and vehicle-specific (especially for hybrids/EVs).',
      difficulty: Difficulty.moderate,
      estimatedTime: null,
      tools: [
        GuideTool('Owner manual'),
        GuideTool('Flashlight'),
        GuideTool('Safety glasses', isProtective: true),
        GuideTool('Insulated gloves (inspection only)', isProtective: true),
      ],
      prerequisites: [
        'Vehicle is off, parked safely, and keys removed.',
        'You have located the battery using the owner manual (some are in trunk/under seat).',
        'You are not attempting jump-starting or disconnecting terminals.',
      ],
      safetyChecklist: [
        'No smoking, sparks, or flames near the battery (hydrogen gas risk).',
        'Eye protection is worn during inspection.',
        'Metal jewelry/tools kept away from battery terminals.',
        'Battery is not cracked, leaking, or swollen before any closer look.',
      ],
      criticalWarnings: [
        'DANGER: Do not attempt jump-starting from this app. Jump-start procedures are vehicle-specific and can cause injury, fire, or damage. Follow the owner manual or call qualified roadside assistance.',
        'DANGER: Do not handle a damaged, leaking, or swollen battery. Keep away and seek professional help.',
        'WARNING: Hybrid/EV high-voltage systems are not DIY. Only qualified technicians should service them.',
        'WARNING: Batteries contain acid and can produce explosive gas. Avoid sparks and short circuits.',
      ],
      steps: [
        GuideStep(
          title: 'Identify the battery and its location',
          instruction:
              'Use the owner manual to locate the battery. Some vehicles place it in the engine bay, trunk, or under a seat. Identify positive (+) and negative (-) markings without touching terminals.',
        ),
        GuideStep(
          title: 'Recognize common warning signs',
          instruction:
              'Slow cranking, dim lights, dashboard battery warning, clicking sound, or electrical issues can indicate battery or charging problems. These are signs to investigate — not a diagnosis.',
        ),
        GuideStep(
          title: 'Do a visual safety check (no tools on terminals)',
          instruction:
              'Look for corrosion (white/blue powder), loose hold-down, cracks, bulging, or leaks. Do not touch corrosion or liquid. If damage is present, stop and get professional help.',
          caution: 'Do not disconnect or reconnect terminals.',
        ),
        GuideStep(
          title: 'Understand compatibility',
          instruction:
              'Replacement batteries must match the vehicle’s required size, terminal layout, and specifications (e.g., capacity/CCA) per the owner manual. Many modern cars also require battery registration/coding by a professional.',
        ),
        GuideStep(
          title: 'Get the right help',
          instruction:
              'For a flat battery, use roadside assistance or follow the manufacturer manual exactly. For replacement, a qualified technician can confirm the correct battery and install/register it safely.',
        ),
      ],
      sources: [
        SourceReference(
          name: 'Vehicle Owner Manual (manufacturer-specific)',
          applicableTo: 'Your exact vehicle make/model/year',
          revisionDate: 'Always use the manual supplied with your vehicle',
        ),
        SourceReference(
          name: 'AA — Car battery advice (general guidance)',
          applicableTo: 'General educational reference (UK)',
          revisionDate: 'Accessed 2026-12-21',
          urlNote: 'https://www.theaa.com/driving-advice',
        ),
      ],
      verificationStatus: VerificationStatus.demoOnly,
      demoLabel:
          'DEMO/EDUCATIONAL: Awareness only. No jump-start or terminal procedures. Follow manufacturer instructions / roadside assistance.',
      supportsArDemo: true,
      professionalHelpNote:
          'Call roadside assistance or a qualified technician for jump-starting, replacement, damaged batteries, hybrids/EVs, or charging-system faults.',
    ),
  ];

  static MaintenanceGuide? byId(String id) {
    for (final g in guides) {
      if (g.id == id) return g;
    }
    return null;
  }
}
