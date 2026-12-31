import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbc_screening_app/presentation/cubit/registration/registration_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/registration/registration_state.dart';
import 'package:tbc_screening_app/presentation/widgets/responsive_container.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  late RegistrationCubit _registrationCubit;

  @override
  void initState() {
    super.initState();
    _registrationCubit = RegistrationCubit()..loadPuskesmas();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _registrationCubit.close();
    super.dispose();
  }

  Future<void> _register(
      String? selectedPuskesmas, String? selectedDesa) async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedPuskesmas == null || selectedDesa == null) {
      setState(() {
        _errorMessage = 'Pilih Puskesmas dan Desa terlebih dahulu.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
              email: _emailController.text.trim(),
              password: _passwordController.text);

      String uid = userCredential.user!.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'puskesmas': selectedPuskesmas,
        'alamat': selectedDesa,
        'role': 'examiner',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful!')),
        );
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = e.message;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.blueAccent),
      labelText: label,
      filled: true,
      fillColor: Colors.blueGrey[50],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
      ),
      labelStyle: const TextStyle(color: Colors.blueGrey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocProvider.value(
      value: _registrationCubit,
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F8FB),
        body: ResponsiveAuthShell(
          heroTitle: 'Daftar Akun Pemeriksa',
          heroSubtitle:
              'Bergabung bersama tim Puskesmas untuk mencatat dan memantau skrining TBC secara cepat.',
          formCard: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.blueGrey.withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      'Create Account',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Register to get started',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.blueGrey,
                      ),
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _nameController,
                      decoration: _inputDecoration('Name', Icons.person),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 18),

                    // Cascading Puskesmas & Desa Dropdowns
                    BlocBuilder<RegistrationCubit, RegistrationState>(
                      builder: (context, state) {
                        if (state is RegistrationLoading) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (state is RegistrationError) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            child: Text(
                              state.message,
                              style: const TextStyle(color: Colors.red),
                            ),
                          );
                        }

                        if (state is RegistrationPuskesmasLoaded) {
                          return Column(
                            children: [
                              // Dropdown 1: Puskesmas
                              DropdownButtonFormField<String>(
                                value: state.selectedPuskesmas,
                                decoration: _inputDecoration(
                                    'Puskesmas', Icons.local_hospital),
                                items: state.puskesmasList
                                    .map((p) => DropdownMenuItem(
                                          value: p.name,
                                          child: Text(p.name ?? ''),
                                        ))
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    context
                                        .read<RegistrationCubit>()
                                        .selectPuskesmas(value);
                                  }
                                },
                                validator: (value) =>
                                    value == null || value.isEmpty
                                        ? 'Pilih Puskesmas'
                                        : null,
                              ),
                              const SizedBox(height: 18),

                              // Dropdown 2: Desa (cascading, depends on Puskesmas)
                              if (state.isLoadingDesa)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  ),
                                )
                              else
                                DropdownButtonFormField<String>(
                                  value: state.selectedDesa,
                                  decoration: _inputDecoration(
                                      'Desa (Village)', Icons.location_on),
                                  items: state.desaList
                                      .map((d) => DropdownMenuItem(
                                            value: d.name,
                                            child: Text(d.name ?? ''),
                                          ))
                                      .toList(),
                                  onChanged: state.selectedPuskesmas == null
                                      ? null
                                      : (value) {
                                          if (value != null) {
                                            context
                                                .read<RegistrationCubit>()
                                                .selectDesa(value);
                                          }
                                        },
                                  validator: (value) =>
                                      value == null || value.isEmpty
                                          ? 'Pilih Desa'
                                          : null,
                                  disabledHint:
                                      const Text('Puskesmas harus Terisi'),
                                ),
                            ],
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),
                    const SizedBox(height: 18),

                    TextFormField(
                      controller: _emailController,
                      decoration: _inputDecoration('Email', Icons.email),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) =>
                          value == null || !value.contains('@')
                              ? 'Enter a valid email'
                              : null,
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _passwordController,
                      decoration: _inputDecoration('Password', Icons.lock),
                      obscureText: true,
                      validator: (value) => value == null || value.length < 6
                          ? 'Password must be at least 6 characters'
                          : null,
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _phoneController,
                      decoration: _inputDecoration('Phone Number', Icons.phone),
                      keyboardType: TextInputType.phone,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Enter your phone number'
                          : null,
                    ),
                    const SizedBox(height: 28),
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                              color: Colors.red, fontWeight: FontWeight.w600),
                        ),
                      ),
                    BlocBuilder<RegistrationCubit, RegistrationState>(
                      builder: (context, state) {
                        final selectedPuskesmas =
                            state is RegistrationPuskesmasLoaded
                                ? state.selectedPuskesmas
                                : null;
                        final selectedDesa =
                            state is RegistrationPuskesmasLoaded
                                ? state.selectedDesa
                                : null;

                        return SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : () =>
                                    _register(selectedPuskesmas, selectedDesa),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 2,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const Text(
                                    'Register',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Already have an account?"),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: const Text(
                            "Sign In",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
        ),
      ),
    );
  }
}
